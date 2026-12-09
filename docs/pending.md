# Pekerjaan tertunda

- Tes Wi-Fi dengan iwd menunggu adaptor Wi-Fi yang terlihat di guest. Ethernet virtual sudah diuji.
- Tes pairing Bluetooth dengan Blueman menunggu adaptor Bluetooth yang terlihat di guest.

## Berbagi VM sebagai OVA

Siapkan salinan khusus distribusi, periksa lisensi paket dan aset, lalu keluarkan kredensial, sesi akun, profil browser, kunci, riwayat terminal, file pribadi, cadangan, dan koneksi jaringan privat dari salinan tersebut. Jalankan pembersihan dan shutdown manual pada salinan setelah pemeriksaan. Di VirtualBox Manager pada Windows, pilih **File → Export Appliance**, pilih salinan VM, dan simpan sebagai OVA. Import dengan **File → Import Appliance**. Periksa UEFI, pilihan jaringan, kebijakan alamat MAC, dan boot pada VM hasil import sebelum membagikan. Simpan OVA di luar repo. [Panduan ekspor Oracle VirtualBox](https://download.virtualbox.org/virtualbox/7.0.16/UserManual.pdf#page=47).
