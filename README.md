# Sell Out Vini

Web mobile untuk input sell out, monitoring, ITG, dan pencapaian JKS Vini. Static site (tanpa build) + Supabase.

## Isi folder
- `index.html` : seluruh aplikasi
- `config.js` : URL dan anon key Supabase, PIN (default 2345)
- `Template_Upload_Web_Vini.xlsx` : template upload (diunduh dari menu Upload)
- `supabase/schema.sql` : buat tabel
- `supabase/seed.sql` : isi SKU (Arjuna + Bima), 6 toko JKS, ITG, history

## A. Siapkan Supabase
1. Buka supabase.com, login, **New project** (nama bebas, mis. `sellout-vini`, pilih region Singapore, catat password database).
2. Tunggu project selesai dibuat, lalu buka **SQL Editor** > **New query**.
3. Buka `supabase/schema.sql`, copy semua isinya, tempel, klik **Run**. Harus muncul "Success".
4. Query baru lagi: buka `supabase/seed.sql`, copy semua, tempel, **Run**. (File agak panjang, itu normal.)
5. Cek di **Table Editor**: tabel `skus` (±290 baris), `stores` (6), `itg` (6), `history` (378).
6. Buka **Project Settings > API**. Copy dua hal:
   - **Project URL** (https://xxxx.supabase.co)
   - **anon public** key (bukan service_role)

## B. Isi config.js
Buka `config.js`, ganti:
```js
SUPABASE_URL: "https://xxxx.supabase.co",
SUPABASE_ANON_KEY: "eyJhbGciOi...",
PIN: "2345",
```
Jangan pernah pakai service_role key di sini.

## C. GitHub + Vercel
1. Buat repository baru di GitHub (mis. `sellout-vini`), upload semua isi folder ini (index.html, config.js, template xlsx, README, folder supabase) ke root repo.
2. Buka vercel.com, **Add New > Project**, pilih repo tadi, **Framework Preset: Other**, kosongkan Build Command dan Output Directory, klik **Deploy**.
3. Buka link Vercel di HP, masukkan PIN 2345. Tambahkan ke Home Screen supaya seperti aplikasi.

Kalau mengubah config.js lagi, commit di GitHub dan Vercel akan deploy ulang otomatis.

## D. Pakai
- **Input**: pilih tanggal, toko, cari SKU, pilih satuan (DUS / PACK / PCS), isi qty, Tambah. Akumulasi per toko dan per hari langsung muncul.
- **Upload**: unduh template, isi, upload. Sheet JKS, target, ITG, history memakai upsert (menimpa baris yang sama). Sheet SELLOUT selalu menambah baris baru.

## Catatan penting
- **Harga**: omset = qty dus x `price_dus` di tabel `skus`. Harga SKU Arjuna diambil dari katalog, lalu dari rata-rata realisasi omset/qty database (kolom `price_source`). SKU Bima belum punya harga, jadi omsetnya 0 sampai kolom `price_dus` diisi di Table Editor.
- **Konversi PACK/PCS**: dihitung dari teks isi kemasan. Kolom `pcs_per_dus` dan `pcs_per_pack` bisa dikoreksi manual di tabel `skus`. Kalau kosong, satuan itu tidak bisa dipilih untuk SKU tersebut.
- **Kategori**: kolom `category` baru terisi untuk SKU yang ada di database katalog. Sisanya tampil "Lainnya" di Pencapaian per kategori.
- **ITG**: actual diambil dari Excel (kolom Actual Nov/Des), bukan dari input sell out.
- **Keamanan**: PIN hanya kunci ringan di aplikasi. Data dilindungi dengan anon key, jadi jangan sebar link atau key ke orang luar.
