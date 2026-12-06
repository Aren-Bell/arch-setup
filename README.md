# Setup Arch Linux di VirtualBox

Audit dilakukan pada 6 Desember 2026 (WIB). Jalankan perubahan administratif dari terminal di desktop Arch. Shell Codex menerapkan `NoNewPrivs`, sehingga tidak bisa mengambil hak root lewat `sudo`.

- [Audit VM](docs/audit.md)
- [Cadangan, instalasi dan pemulihan](docs/changes.md)
- [Hasil pemeriksaan dan uji lanjutan](docs/verification.md)
- [Pekerjaan tertunda, Btrfs dan distribusi OVA](docs/pending.md)

## Mulai untuk anggota kelompok

Siapkan VM Arch Linux x86-64 yang sudah terpasang dan dapat masuk ke desktop. Salin atau clone repo ini ke `~/arch-setup` pada akun masing-masing. Jalankan langkah administrasi dari terminal lokal VM dengan `sudo`. Paket di [manifest](packages/official.txt) memakai repo resmi Arch. Jika pacman menanyakan backend Qt Multimedia, pilih `qt6-multimedia-ffmpeg`.

1. Cek `findmnt /boot`, `bootctl status`, dan `ip -br link` di VM sendiri. Panduan UKI Zen mengasumsikan **UEFI, systemd-boot, dan EFI System Partition di `/boot`**. Jika tata letak boot berbeda, selesaikan bagian lain dan sesuaikan langkah boot sebelum melanjutkan bagian Zen.
2. Ikuti [panduan instalasi dan pemulihan](docs/changes.md) dari pencadangan sampai instalasi paket. Pakai nama interface Ethernet milik VM sendiri saat migrasi NetworkManager.
3. Pilih Xfce dari layar login. Untuk memakai tampilan kelompok, salin konfigurasi Xfce yang disediakan sebelum login Xfce pertama, mengikuti petunjuk pada bagian berikut.
4. Jalankan `./scripts/check-setup.sh` untuk melihat paket, kernel, dan status layanan, lalu ikuti [daftar verifikasi](docs/verification.md). Hasil audit yang tercatat berasal dari VM awal, termasuk nama perangkat dan versi pada waktu pengujian. Periksa hasil VM sendiri sebelum menyerahkan tugas.

Aplikasi dan akun dibuat di setiap VM. Kredensial, konfigurasi privat, dan disk VM tidak disimpan di repo. Postman dipasang per pengguna dari unduhan resmi vendor. Jika kelompok ingin mengimpor mesin yang sudah dikonfigurasi, ikuti [panduan ekspor dan impor OVA](docs/pending.md#berbagi-vm-sebagai-ova) dari salinan khusus distribusi.

## Sesi Xfce

Setelah instalasi, simpan pekerjaan, keluar dari MATE secara manual, pilih **Xfce Session** pada pemilih sesi LightDM, lalu masuk. Untuk kembali, pilih **MATE** dari pemilih yang sama.

Konfigurasi lokal sudah menyiapkan panel atas dengan menu, tombol jendela, tray dan jam, serta dock bawah dengan Thunar, Kitty, Apps Finder dan Pavucontrol. Tema Adwaita-dark, ikon Papirus-Dark dan Noto Sans 10 telah disimpan. Uji `Super+E` untuk Thunar dan `Super+R` untuk Apps Finder. Atur `Super+Return` untuk Kitty di **Keyboard → Application Shortcuts** jika diinginkan. Setelah migrasi jaringan, uji bahwa `nm-applet` tampil di tray.

Untuk mengulang konfigurasi pada akun baru yang belum punya pengaturan Xfce, salin dua file `configs/xfce4/*.xml` ke `~/.config/xfce4/xfconf/xfce-perchannel-xml/` sebelum login Xfce. Pada akun yang sudah dikonfigurasi, cadangkan dua file itu sebelum mengedit. Untuk kembali ke bawaan setelah mengikuti setup ini, keluar dari Xfce secara manual, lalu pindahkan dua file tersebut ke cadangan privat.

Gunakan tema bawaan GTK dan paket ikon Papirus dari repo resmi Arch. Periksa lisensi paket ikon dengan `pacman -Qi papirus-icon-theme` setelah instalasi. Vim sudah tersedia sebagai editor coding. Codex yang sudah digunakan dipertahankan sebagai AI harness.
