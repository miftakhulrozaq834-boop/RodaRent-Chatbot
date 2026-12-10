# RodaRent Chatbot

## Deskripsi
RodaRent Chatbot merupakan aplikasi chatbot yang dikembangkan sebagai asisten admin pada sistem manajemen rental mobil RodaRent.

Chatbot ini membantu admin memperoleh informasi dan panduan mengenai penggunaan aplikasi, seperti pengelolaan data mobil, transaksi penyewaan, pengembalian kendaraan, dan informasi lainnya.

Project ini dikembangkan menggunakan Flutter sebagai antarmuka aplikasi serta PHP dan JSON sebagai backend dan basis pengetahuan chatbot.

## Fitur
- Menjawab pertanyaan seputar pengelolaan rental mobil.
- Memberikan panduan penambahan, pengeditan, dan penghapusan data mobil.
- Memberikan informasi mengenai transaksi penyewaan.
- Memberikan panduan proses pengembalian kendaraan.
- Menyediakan variasi pertanyaan dan jawaban.
- Memilih jawaban secara acak.
- Menangani pertanyaan yang tidak dikenali.
- Menyediakan tampilan chatbot modern minimalis dengan warna putih, hitam, dan kuning.

## Teknologi yang Digunakan
- Flutter dan Dart: antarmuka aplikasi.
- PHP: pemrosesan pertanyaan dan jawaban.
- JSON: penyimpanan data pengetahuan chatbot.
- HTTP: komunikasi antara aplikasi Flutter dan backend PHP.
- XAMPP: server lokal untuk menjalankan backend.

## Metode Chatbot
Chatbot menggunakan metode pencocokan teks dengan fungsi `similar_text()` pada PHP.

Proses kerja:
1. Admin memasukkan pertanyaan melalui aplikasi.
2. Pertanyaan dikirim ke backend PHP.
3. Sistem melakukan normalisasi teks.
4. Sistem membandingkan pertanyaan dengan variasi pertanyaan yang tersimpan dalam `data.json`.
5. Sistem memilih kategori dengan nilai kemiripan tertinggi.
6. Jika nilai kemiripan memenuhi batas minimum, sistem memilih salah satu jawaban secara acak.
7. Jika pertanyaan tidak dikenali, sistem memberikan jawaban alternatif.

## Struktur Project
```text
RodaRent-Chatbot/
├── rodarent/
│   ├── lib/
│   │   ├── main.dart
│   │   └── screens/
│   │       └── chatbot_screen.dart
│   ├── android/
│   ├── pubspec.yaml
│   └── ...
├── backend/
│   ├── index.php
│   ├── funcs.php
│   └── data.json
└── README.md
```

## Cara Menjalankan

### 1. Menjalankan Backend
- Instal dan buka XAMPP.
- Aktifkan Apache.
- Salin folder `backend` ke `C:\xampp\htdocs\`.
- Ubah nama folder hasil salinan menjadi `rodarent_bot`.
- Pastikan file `index.php`, `funcs.php`, dan `data.json` berada di dalam folder tersebut.

### 2. Menjalankan Flutter
Buka terminal pada folder `rodarent`, kemudian jalankan:

```bash
flutter pub get
flutter run -d chrome
```

### 3. Pengujian Backend
Buka alamat berikut pada browser:

```text
http://localhost/rodarent_bot/index.php?key=qna-st407&input=halo
```

Jika berhasil, backend akan memberikan respons JSON dengan status pesan `OK`.

## Pengembang
Project ini dikembangkan sebagai pengembangan chatbot untuk sistem manajemen rental mobil RodaRent.
