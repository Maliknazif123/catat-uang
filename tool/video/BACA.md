# Membuat ulang video tutorial

1. Jalankan demo web di `http://localhost:8765/catat-uang/`, lalu `node rekam.js` (Playwright) untuk merekam layar dan mencatat waktu tiap adegan ke `marks.json`.
2. Taruh 7 suara narator (ElevenLabs, suara "Aita") di `/tmp/vid/audio/1.mp3` … `7.mp3`.
3. `python3 rakit.py` merakit video 1080x1920 dengan teks (huruf Plus Jakarta Sans).

Saat rilis di Play Store: tambahkan penutup "Download di Play Store" dengan gaya huruf yang sama.
