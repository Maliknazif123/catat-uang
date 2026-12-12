// Sumber web/drift_worker.js (database di versi web/demo).
// Kalau versi paket drift diperbarui, buat ulang dengan:
//   dart compile js -O4 -o web/drift_worker.js tool/drift_worker.dart
import 'package:drift/wasm.dart';

void main() => WasmDatabase.workerMainForOpen();
