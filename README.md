# Warnet Life Simulator 3D

Prototype game Android 3D first-person menggunakan Godot 4.

## Fitur prototype
- Ruangan warnet 3D dibuat secara procedural.
- Enam station komputer dengan meja, monitor, keyboard, mouse, dan kursi.
- First-person controller.
- Kontrol sentuh: sisi kiri layar untuk bergerak, sisi kanan untuk melihat.
- Tombol INTERAKSI untuk memulai sesi komputer.
- Simulasi pendapatan Rp5.000 setelah sesi 12 detik.
- Jam simulasi sederhana.

## Membuka project
1. Install Godot 4.3 atau lebih baru.
2. Buka Godot Project Manager.
3. Klik Import, pilih `project.godot`.
4. Jalankan project dengan tombol Play.

## Kontrol
### Android
- Sentuh dan geser di sisi kiri layar untuk bergerak.
- Geser sisi kanan layar untuk melihat.
- Arahkan crosshair ke monitor, lalu tekan INTERAKSI.
- Tahan tombol LARI untuk bergerak cepat.

### PC untuk pengujian
- WASD untuk bergerak.
- Mouse untuk melihat.
- E atau klik kiri untuk interaksi.
- Shift untuk berlari.
- Esc untuk melepas mouse.

## Export Android
1. Install Android build template melalui Editor > Manage Export Templates.
2. Siapkan Android SDK dan JDK sesuai dokumentasi Godot.
3. Project > Export > Add Android.
4. Atur package name, misalnya `com.ryzan.warnetlifesimulator`.
5. Export APK debug untuk pengujian.

## Catatan
Ini adalah prototype fondasi gameplay, bukan game final. Model 3D saat ini dibuat dari primitive mesh agar project dapat dijalankan tanpa mengunduh asset eksternal. NPC, sistem toko/upgrade, save game, audio, dan model realistis detail merupakan tahap pengembangan berikutnya.
