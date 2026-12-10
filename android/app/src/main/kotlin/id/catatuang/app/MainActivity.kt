package id.catatuang.app

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Layar utama aplikasi.
 *
 * Selain menampilkan Flutter, kelas ini meneruskan "aksi" dari widget layar
 * utama dan pintasan ikon (misalnya "catat") ke kode Dart lewat MethodChannel.
 */
class MainActivity : FlutterActivity() {
    private var saluran: MethodChannel? = null
    private var aksiAwal: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        aksiAwal = intent?.getStringExtra(EXTRA_AKSI)
        saluran = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SALURAN).also {
            it.setMethodCallHandler { call, result ->
                if (call.method == "ambilAksiAwal") {
                    // Diberikan sekali saja supaya tidak terulang.
                    result.success(aksiAwal)
                    aksiAwal = null
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    // Dipanggil kalau aplikasi sudah terbuka lalu widget/pintasan ditekan lagi.
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        intent.getStringExtra(EXTRA_AKSI)?.let { saluran?.invokeMethod("aksi", it) }
    }

    companion object {
        const val SALURAN = "catat_uang/aksi"
        const val EXTRA_AKSI = "aksi"
        const val AKSI_CATAT = "catat"
    }
}
