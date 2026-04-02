import 'dart:io';
import 'package:path/path.dart' as p;

class RouteGenerator {
  final String rootDir;
  RouteGenerator(this.rootDir);

  Future<void> generate() async {
    final appDir = Directory(p.join(rootDir, 'lib', 'app'));
    if (!appDir.existsSync()) {
      stdout.writeln('Warning: lib/app directory not found. Skipping route generation.');
      return;
    }

    final outDir = Directory(p.join(rootDir, 'lib', 'generated', 'routes'));
    if (!outDir.existsSync()) {
      outDir.createSync(recursive: true);
    }

    final routes = <_RouteInfo>[];
    await _scanDirectory(appDir, '', routes);

    _writeRoutesFile(outDir, routes);
    stdout.writeln('✅ Generated app_routes.g.dart');
  }

  Future<void> _scanDirectory(Directory dir, String currentPath, List<_RouteInfo> routes) async {
    final entities = dir.listSync();
    
    // Look for layout.dart and binding.dart
    final hasLayout = entities.any((e) => e is File && p.basename(e.path) == 'layout.dart');
    final hasBinding = entities.any((e) => e is File && p.basename(e.path) == 'binding.dart');
    String? bindingClassName;
    
    if (hasBinding) {
      final bindingFile = File(p.join(dir.path, 'binding.dart'));
      final content = bindingFile.readAsStringSync();
      final match = RegExp(r'class\s+([A-Za-z0-9_]+)\s+(extends|implements)\s+FuexBinding').firstMatch(content);
      if (match != null) {
        bindingClassName = match.group(1);
      }
    }
    
    for (var entity in entities) {
      if (entity is Directory) {
        final dirName = p.basename(entity.path);
        
        // Skip ignored directories
        if (dirName.startsWith('.')) continue;

        // Route Groups mapping like (auth) => ignored in path mapping
        String nextPath = currentPath;
        bool isProtected = currentPath.contains('(protected)'); // Example inference
        
        if (dirName.startsWith('(') && dirName.endsWith(')')) {
           // It's a group, don't append to URL path
           isProtected = dirName == '(protected)';
        } else {
           // Handle path params like [id]
           String segment = dirName;
           if (segment.startsWith('[...') && segment.endsWith(']')) {
             // catch all
             segment = segment; // keep as is for FuexRouteParser
           } else if (segment.startsWith('[') && segment.endsWith(']')) {
             segment = ':${segment.substring(1, segment.length - 1)}';
           }
           nextPath = currentPath.isEmpty ? '/$segment' : '$currentPath/$segment';
        }

        await _scanDirectory(entity, nextPath, routes);
      } else if (entity is File && p.basename(entity.path) == 'page.dart') {
        final fileUri = p.relative(entity.path, from: p.join(rootDir, 'lib'));
        String finalPath = currentPath.isEmpty ? '/' : currentPath;
        
        bool isProtected = entity.path.contains('(protected)');
        
        routes.add(_RouteInfo(
          path: finalPath,
          fileUri: fileUri,
          hasLayout: hasLayout,
          isProtected: isProtected,
          layoutUri: hasLayout ? p.relative(p.join(dir.path, 'layout.dart'), from: p.join(rootDir, 'lib')) : null,
          hasBinding: bindingClassName != null,
          bindingUri: bindingClassName != null ? p.relative(p.join(dir.path, 'binding.dart'), from: p.join(rootDir, 'lib')) : null,
          bindingClassName: bindingClassName,
        ));
      }
    }
  }

  void _writeRoutesFile(Directory outDir, List<_RouteInfo> routes) {
    final pubspecFile = File(p.join(rootDir, 'pubspec.yaml'));
    String packageName = 'my_app';
    if (pubspecFile.existsSync()) {
      final lines = pubspecFile.readAsLinesSync();
      for (final line in lines) {
        if (line.startsWith('name:')) {
          packageName = line.split(':').last.trim();
          break;
        }
      }
    }

    final file = File(p.join(outDir.path, 'app_routes.g.dart'));
    final buffer = StringBuffer();

    buffer.writeln('// GENERATED CODE - DO NOT MODIFY BY HAND');
    buffer.writeln('// **************************************************************************');
    buffer.writeln('// Fuex Route Generator');
    buffer.writeln('// **************************************************************************');
    buffer.writeln();
    buffer.writeln("import 'package:fuex/fuex.dart';");
    
    // Import all pages
    for (var i = 0; i < routes.length; i++) {
      buffer.writeln("import 'package:$packageName/${routes[i].fileUri}' as page_$i;");
      if (routes[i].hasLayout) {
        buffer.writeln("import 'package:$packageName/${routes[i].layoutUri}' as layout_$i;");
      }
      if (routes[i].hasBinding) {
        buffer.writeln("import 'package:$packageName/${routes[i].bindingUri}' as binding_$i;");
      }
    }

    buffer.writeln();
    buffer.writeln('final List<FuexRouteEntry> appRoutes = [');
    for (var i = 0; i < routes.length; i++) {
      final r = routes[i];
      buffer.writeln('  FuexRouteEntry(');
      buffer.writeln("    path: '${r.path}',");
      buffer.writeln('    builder: (context) => const page_$i.Page(),');
      if (r.hasLayout) {
        buffer.writeln('    layout: layout_$i.layoutWrapper,');
      }
      if (r.hasBinding) {
        buffer.writeln('    binding: binding_$i.${r.bindingClassName}(),');
      }
      if (r.isProtected) {
        buffer.writeln('    isProtected: true,');
      }
      buffer.writeln('  ),');
    }
    buffer.writeln('];');

    file.writeAsStringSync(buffer.toString());
  }
}

class _RouteInfo {
  final String path;
  final String fileUri;
  final bool hasLayout;
  final String? layoutUri;
  final bool hasBinding;
  final String? bindingUri;
  final String? bindingClassName;
  final bool isProtected;

  _RouteInfo({
    required this.path, 
    required this.fileUri, 
    this.hasLayout = false, 
    this.layoutUri,
    this.hasBinding = false,
    this.bindingUri,
    this.bindingClassName,
    this.isProtected = false,
  });
}
