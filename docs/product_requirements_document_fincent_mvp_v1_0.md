# Product Requirements Document (PRD): Fincent (MVP v1.0)

## 1. Ringkasan Produk
* **Nama Produk:** Fincent
* **Platform Target:** Android (distribusi file `.apk` gratis via GitHub Releases; *codebase* Flutter siap untuk iOS di masa depan).
* **Latar Belakang Masalah:** Banyak aplikasi pencatat keuangan populer (seperti Money+) memiliki fitur harian yang lengkap, tetapi tampilannya terlalu padat (*visual clutter*), alur inputnya berbelit, dan sifatnya pasif—hanya mencatat angka tanpa membantu pengguna mengevaluasi kebiasaan belanjanya.
* **Solusi:** Aplikasi pencatat keuangan Android berbasis **Offline-First** dengan antarmuka bersih, input transaksi cepat (kurang dari 5 detik), serta dilengkapi **AI Financial Advisor** *on-demand* yang mampu membaca ringkasan keuangan lokal secara otomatis.
* **Tujuan Portofolio:** Mendemonstrasikan kemampuan pengembangan *mobile* (Flutter), manajemen database relasional lokal (SQLite), arsitektur *offline-first*, keamanan integrasi API AI (*serverless proxy*), serta *product & UX thinking*.

---

## 2. Tech Stack & Arsitektur Sistem

| Komponen | Teknologi | Alasan & Ketentuan Teknis |
| :--- | :--- | :--- |
| **Mobile App** | Flutter (Dart) | Satu *codebase* untuk Android & iOS, performa *native* mulus. |
| **Database Lokal** | SQLite (`sqflite`) | 100% *offline* untuk fitur inti. Wajib mengaktifkan `PRAGMA foreign_keys = ON;`. Nominal uang disimpan sebagai `INTEGER` (IDR) agar bebas dari *bug* pembulatan koma. |
| **AI Backend Proxy** | Cloudflare Workers / Vercel Functions | Menjembatani aplikasi Android ke API LLM (Gemini API / Groq) agar **API Key tidak tertanam di dalam APK**. |
| **Keamanan AI** | Rate Limiting & Prompt Locking | Membatasi jumlah pesan per IP/hari dan mengunci *system prompt* di sisi server agar AI hanya melayani konsultasi keuangan. |

---

## 3. Struktur Navigasi
Menggunakan **4 Tab Bottom Navigation Bar + 1 Tombol Tengah (`+`)**:
1. **Home (Dashboard):** Total saldo, daftar dompet, tombol cepat Transfer, ringkasan Goals, dan transaksi terbaru.
2. **Transaksi:** Riwayat lengkap dengan *toggle* tampilan **Daftar** dan **Kalender**.
3. **Quick Add (`+`):** *Bottom sheet* input cepat dengan kalkulator bawaan (bisa diakses dari tab mana saja).
4. **Analisis:** Sub-tab **Statistik** (grafik), **Budget** (batas pengeluaran), dan **Goals** (target tabungan).
5. **AI Advisor:** *Chat room* dua arah untuk konsultasi keuangan.
* **Pengaturan (Ikon Gear di Home):** Kelola kategori, Muat Data Demo, Export CSV, dan Reset Data.

---

## 4. Spesifikasi Fitur MVP

### F1. Manajemen Dompet (*Multi-Wallet*)
* **CRUD Dompet:** Tambah, edit, dan hapus dompet (nama, saldo awal, pilihan ikon, dan warna kartu).
* **Transfer Antar Dompet:** Memindahkan saldo dari Dompet A ke Dompet B. Secara akuntansi, saldo kedua dompet berubah tetapi **tidak dihitung sebagai pemasukan atau pengeluaran** di laporan bulanan.

### F2. Pencatatan Transaksi & Kalkulator Bawaan
* **3 Tipe Transaksi:** Pengeluaran (*Expense*), Pemasukan (*Income*), dan Transfer.
* **Built-in Calculator Keypad:** Pengguna bisa langsung melakukan operasi hitung sederhana (`+`, `-`, `×`, `÷`) di kolom nominal tanpa keluar aplikasi, lengkap dengan *auto-format* pemisah ribuan.
* **Sinkronisasi Saldo Atomik:** Penambahan, pengeditan, atau penghapusan transaksi otomatis memperbarui saldo dompet terkait menggunakan *database transaction* SQLite agar saldo tidak pernah meleset.

### F3. Riwayat Transaksi (*List* & *Calendar View*)
* **Toggle Daftar / Kalender:** Pengguna bisa melihat riwayat dalam bentuk daftar yang dikelompokkan per tanggal, atau dalam bentuk **Kalender Bulanan** yang menampilkan ringkasan total masuk/keluar di tiap tanggal.
* **Filter & Pencarian:** Filter berdasarkan bulan, tipe transaksi, kategori, dan dompet, serta pencarian berdasarkan teks catatan.

### F4. Kategori Kustom
* **Pre-populated Categories:** Saat database dibuat pertama kali (`onCreate`), aplikasi otomatis mengisi kategori standar (*Makan & Minum, Transport, Belanja, Tagihan, Hiburan, Gaji, Bonus*).
* **CRUD Kategori:** Pengguna dapat menambah kategori baru dengan nama, tipe, ikon, dan warna pilihan.

### F5. Dashboard, Statistik & Budgeting
* **Grafik Statistik:**
  * *Donut Chart* untuk proporsi pengeluaran per kategori pada bulan terpilih.
  * *Bar Chart* untuk perbandingan pemasukan vs pengeluaran 6 bulan terakhir.
* **Budgeting Bulanan:** Pengguna menetapkan batas maksimal pengeluaran per kategori. Dilengkapi *progress bar* dengan indikator warna:
  * **Hijau:** Aman (di bawah 80%).
  * **Kuning:** Waspada (80% hingga 99%).
  * **Merah:** *Overbudget* (100% ke atas).

### F6. Target Tabungan (*Goals*)
* **CRUD Goals:** Buat target tabungan (nama target, nominal target, target tanggal, ikon/warna).
* **Setor Tabungan (*+ Nabung*):** Memilih dompet sumber dan nominal setoran; saldo dompet otomatis berkurang dan progres target langsung bertambah (tercatat di riwayat agar alur uang tetap transparan).

### F7. AI Advisor Chat Room (*On-Demand Online*)
* **Injeksi Konteks Otomatis:** Sebelum mengirim pesan pengguna ke *backend proxy*, Flutter menghitung ringkasan akurat dari SQLite (total saldo, pemasukan/pengeluaran bulan ini vs bulan lalu, 3 kategori terbesar, status budget, dan progres goals) lalu menyertakannya sebagai payload JSON ringan.
* **Quick Prompt Chips:** Tombol pertanyaan siap klik (misal: *"Bulan ini aku boros gak?"*, *"Cek progres tabungan aku"*, *"Kasih saran hemat bulan depan"*).
* **Perilaku Offline:** Riwayat percakapan disimpan di SQLite sehingga tetap bisa dibaca saat *offline*. Jika tidak ada koneksi internet, kolom input otomatis terkunci dengan banner status *"Mode Offline — Hubungkan internet untuk chat dengan AI"*.
* **Reset Percakapan:** Tombol *"Mulai Chat Baru"* untuk membersihkan riwayat dan konteks chat.

### F8. Utilitas Portofolio (Menu Pengaturan)
* **Muat Data Demo (*1-Click Seeding*):** Mengisi SQLite dengan data dummy realistis selama 3 bulan terakhir (dompet, transaksi, budget, dan goals) agar *recruiter* bisa langsung menguji grafik dan AI Advisor tanpa harus input manual.
* **Export CSV:** Mengekspor daftar transaksi bulan terpilih menjadi file `.csv` yang bisa disimpan atau dibagikan lewat *share sheet* Android.
* **Reset Semua Data:** Menghapus seluruh isi tabel untuk kembali ke kondisi bersih.

---

## 5. Kebutuhan Non-Fungsional (NFR)
* **Offline Reliability:** 100% fitur pencatatan, dompet, budget, goals, dan grafik wajib berjalan normal dalam mode pesawat (*airplane mode*).
* **Error Handling Jaringan:** Kegagalan koneksi atau *timeout* pada tab AI tidak boleh menyebabkan aplikasi *crash*; wajib menampilkan pesan error yang ramah dan tombol coba lagi.
* **Desain & Keterbacaan:** Menggunakan *whitespace* yang lega, hierarki teks jelas, dan angka nominal menggunakan format sejajar (*tabular figures*).
* **Empty State:** Setiap layar yang belum memiliki data wajib menampilkan ilustrasi/pesan singkat beserta tombol aksi utama (bukan layar putih kosong).

---

## 6. Batasan Scope (Out of Scope — Masuk V2)
Fitur-fitur berikut sengaja ditunda agar MVP v1.0 selesai tepat waktu dengan kualitas kode yang bersih:
* Autentikasi akun (*Login/Register*) dan sinkronisasi *cloud* antar perangkat.
* Dukungan multi-mata uang (*multi-currency*) dan konversi kurs otomatis.
* Scan struk otomatis (OCR) dan input berbasis suara.
* Transaksi berulang (*recurring*) otomatis dan notifikasi pengingat harian.
* Distribusi resmi ke Google Play Store & Apple App Store.

---

## 7. Kriteria Selesai (*Definition of Done*) MVP
1. Seluruh fitur F1–F8 berjalan lancar tanpa *bug* perhitungan saldo.
2. File `.apk` rilis (*release build*) berhasil di-install dan dites di perangkat Android fisik.
3. Fitur **Muat Data Demo** dan **AI Advisor** (via proxy) bekerja dengan stabil.
4. Repositori GitHub dilengkapi `README.md` profesional berisi penjelasan masalah/solusi, diagram arsitektur, link unduh APK, dan video demo berdurasi 30–60 detik.