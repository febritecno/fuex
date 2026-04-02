/// Fuex — Flutter Meta-Framework
///
/// A single import gives you:
/// - Folder-based routing with URL params
/// - Granular reactive state (useState, FuexBuilder)
/// - Persistent state (useStorage)
/// - Context-less navigation (Fuex.push / replace / offAll)
/// - Dependency Injection (Fuex.put / find)
/// - Async data fetching (useQuery, useMutation)
/// - Form management with validation (useForm, FuexSchema)
/// - Persistent layouts (FuexLayout)
///
/// ```dart
/// import 'package:fuex/fuex.dart';
/// ```
library fuex;

// Core
export 'src/core/rx.dart';
export 'src/core/fuex_store.dart';
export 'src/core/fuex_env.dart';

// DI
export 'src/di/fuex_di.dart' show FuexDI, FuexDisposable, FuexNotFoundException;
export 'src/di/fuex_binding.dart';

// Network
export 'src/network/fuex_network.dart';

// Models
export 'src/models/query_state.dart';

// Hooks
export 'src/hooks/use_state.dart';
export 'src/hooks/use_storage_state.dart';
export 'src/hooks/use_query.dart' hide clearQueryCache, invalidateQuery;
export 'src/hooks/use_infinite_query.dart';
export 'src/hooks/use_query.dart' show clearQueryCache, invalidateQuery;
export 'src/hooks/use_mutation.dart';
export 'src/hooks/use_form.dart';

// Schema
export 'src/schema/fuex_schema.dart';

// Router
export 'src/router/route_node.dart';
export 'src/router/middleware_interface.dart';
export 'src/router/fuex_router.dart';

// Navigation (Fuex static facade)
export 'src/navigation/fuex_nav.dart';

// Widgets
export 'src/widgets/fuex_app.dart';
export 'src/widgets/fuex_builder.dart';
export 'src/widgets/fuex_obx.dart';
export 'src/widgets/fuex_layout.dart';
export 'src/widgets/fuex_responsive.dart';
