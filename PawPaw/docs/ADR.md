**ADR MODUL A:**
Author: Christabelle Marjorie Halim
## ADR-1: Pemakaian Use Case Tambahan (play dan sleep)
Context: Play dan sleep memiliki beberapa aturan, seperti perubahan Happiness, Hunger, dan Energy, serta melibatkan beberapa repository. Jika seluruh perhitungan dimasukkan ke PetViewModel, ViewModel akan memiliki terlalu banyak tanggung jawab.

Decision: Menggunakan PlayPetUseCase dan SleepPetUseCase untuk menangani aturan bisnis play dan sleep. PetViewModel hanya menerima aksi dari PetScreen dan meneruskannya ke Use Case. Use Case berinteraksi dengan repository yang dibutuhkan.

Rationale: Pemisahan ini menerapkan prinsip Single Responsibility Principle. Logika bisnis ditempatkan di Use Case agar PetViewModel tetap berfokus pada pengelolaan interaksi antara UI dan logika aplikasi.

Rejected alternative: Memasukkan seluruh perhitungan dan aturan play dan sleep langsung ke PetViewModel. Ditolak karena membuat ViewModel memiliki terlalu banyak tanggung jawab dan lebih sulit diuji.

Consequences: Logika bisnis lebih terpisah, mudah dikelola, dan dapat diuji secara independen. Namun, jumlah class bertambah dan terdapat tambahan proses pemanggilan antar-layer.

## ADR-2: Perubahan Status Pet Saat Tidur (Dragon Twist)
Context: Kelompok kami mendapatkan Twist Dragon(TW-02) yang mengubah aturan dasar ketika pet sedang tidur. Setiap satu jam waktu permainan, Energy pet +25 dan Hunger +8, menggantikan perubahan status tidur normal. Aturan ini harus diterapkan secara konsisten setiap kali waktu permainan berjalan.

Decision: Dragon Twist diimplementasikan pada AdvanceTimeUseCase karena aturan ini berkaitan dengan perubahan status pet setiap kali waktu permainan berjalan. Ketika pet sedang tidur, class ini menerapkan tambahan Energy sebesar 25 dan Hunger sebesar 8 setiap jam. 
Sementara itu, SleepPetUseCase tetap bertanggung jawab menangani aksi tidur, seperti validasi dan memulai proses tidur, serta menggunakan AdvanceTimeUseCase untuk menjalankan perkembangan waktu selama pet tidur.

Rationale: AdvanceTimeUseCase dipilih karena perubahan status pet berdasarkan waktu sebaiknya ditangani di satu tempat. Dengan begitu, aturan Dragon Twist tidak hanya bergantung pada aksi tidur dan dapat diterapkan secara konsisten.

Rejected alternative: Mengimplementasikan Dragon Twist langsung di SleepPetUseCase atau PetScreen. Ditolak karena aturan perubahan status akan terlalu bergantung pada proses tidur atau tampilan tertentu, sehingga berisiko menduplikasi logika ketika waktu berjalan melalui proses lain.

Consequences: Aturan Dragon Twist memiliki satu tempat implementasi sehingga lebih mudah dikelola dan diuji. Namun, AdvanceTimeUseCase perlu menangani kondisi tambahan untuk membedakan pet yang sedang tidur dan pet yang tidak tidur.

## **ADR MODUL B:** ##
Author: Alicia Kirty
## ADR-3: Saldo dari Riwayat Transaksi
Context: Setiap perubahan koin harus dicatat. Saldo harus sama dengan 100 ditambah seluruh transaksi dan tidak boleh negatif (FR-TKO-05, FR-TKO-06, FR-TKO-07).

Decision: WalletRepositoryImpl menghitung saldo dari saldo awal dan semua transaksi di _ledger. Semua perubahan koin masuk melalui recordTransaction(). recentTransactions hanya menampilkan 20 transaksi terbaru, tetapi seluruh transaksi tetap disimpan.

Rationale: Flutter menyarankan Single Source of Truth, yaitu satu sumber utama untuk setiap data. Dengan cara ini saldo dan riwayat transaksi tidak perlu disimpan sebagai dua data terpisah.

Rejected alternative: Menyimpan saldo secara terpisah dari riwayat transaksi. Cara ini dapat menyebabkan saldo berbeda dengan total transaksi jika salah satu tidak diperbarui.

Consequences: Saldo lebih mudah diperiksa dan tetap sesuai dengan riwayat. Namun, seluruh transaksi perlu disimpan dan dijumlahkan setiap kali saldo dibaca.

## ADR-4: Harga Barang yang Berubah (Twist 11)
Context: Harga barang berubah secara acak sebesar ±10% setiap katalog dimuat. Harga yang dibayar harus sama dengan harga yang ditampilkan. Harga jual adalah 50% dari harga pembelian, dibulatkan ke bawah (TW-11, FR-TKO-03, FR-TKO-04).

Decision: ShopRepositoryImpl mengacak harga menggunakan Random.nextBool() dan ShopRules.floatingPrice(). BuyItemUseCase memakai harga yang tampil saat pembelian. InventoryRepositoryImpl menyimpan harga pembelian setiap barang. SellItemUseCase menjual barang sejenis yang masuk lebih dahulu (FIFO) dengan setengah harga pembeliannya.

Rationale: Flutter menyarankan pemisahan tanggung jawab antara repository, ViewModel, dan View. Harga diolah di repository dan UI hanya menampilkan hasilnya.

Rejected alternative: Mengacak harga di ShopScreen atau saat pembelian diproses, serta memakai harga katalog terbaru untuk penjualan. Cara ini dapat membuat harga pembayaran atau harga jual tidak sesuai dengan harga pembelian.

Consequences: Harga tampil dan harga bayar tetap sama. Namun, inventory perlu menyimpan harga setiap barang, bukan hanya jumlahnya. FIFO adalah keputusan kelompok karena SRS tidak menentukan urutan penjualan barang sejenis.

**ADR MODUL C:**
Author: Muhammad Rayhan

## ADR-5: AchievementTracker bereaksi pada perubahan repository, bukan dipanggil modul lain
Context: Pencapaian harus dievaluasi segera setelah peristiwa pemicunya,
dari modul mana pun, di layar mana pun (FR-PCP-02), dan hadiahnya dicatat
sebagai transaksi (FR-PCP-01). Datanya tersebar di PetRepository,
GameClockRepository, WalletRepository, dan ExpeditionRepository, yang tidak
boleh saling mengenal (NFR-ARS-05) dan hanya diakses lewat abstract class
(NFR-ARS-06).

Decision: AchievementTracker (lib/domain) menerima kelima repository lewat
konstruktor dan mendengarkan Listenable milik PetRepository, WalletRepository,
GameClockRepository, dan ExpeditionRepository, ditambah stream feedEvents dari
PetRepository untuk Sahabat Pertama dan Dokter Hewan. _evaluate() dijaga flag
_running/_again agar tidak tumpang-tindih dan tidak ada perubahan yang
terlewat. _grant() memanggil AchievementRepository.unlock(id, hour) lebih
dulu (idempoten, status diubah sinkron sebelum menunggu penyimpanan), baru
WalletRepository.recordTransaction dan flush().

Rationale: Buku (Bab 6 dan 8) menekankan pemisahan logika bisnis dari akses
data dan arah dependensi ke abstraksi, sehingga logika lintas repository tinggal
di lapisan domain sementara repository tetap tidak saling tahu. Dengan unlock
lebih dulu, evaluasi yang dipicu oleh transaksi hadiah itu sendiri (Juragan)
tidak membayar dua kali.

Rejected alternative: Modul A dan B memanggil tracker langsung setelah
setiap aksi. Ditolak karena membuat A dan B bergantung pada kelas konkret
Modul C (melanggar NFR-ARS-06) dan mudah terlewat saat ada jalur baru.

Consequences: Modul A harus mengekspos Listenable dan feedEvents
(disepakati di ADR kontrak). Evaluasi bergantung pada notifyListeners() yang
benar di modul lain. Jika aplikasi berhenti tepat antara unlock dan flush,
hadiah bisa hilang; risiko ini diterima karena wallet tidak menolak reward positif.

## ADR-6: ClaimRewardUseCase mengorkestrasi klaim reward dan menjaga klaim ganda

Context: Klaim reward memanggil server yang lambat dan bisa gagal, lalu
mengubah koin, inventory, dan reward pending (FR-EKS-05). Reward tidak boleh
hilang saat server gagal dan tidak boleh diklaim dua kali (TC-19), dan bila tas
penuh item diganti koin senilai 50% harga (TC-20). Melibatkan
ExpeditionRepository, WalletRepository, InventoryRepository (NFR-ARS-05).

Decision: ClaimRewardUseCase memanggil ExpeditionRepository.fetchReward,
lalu mencatat koin lewat WalletRepository, menambah item lewat
InventoryRepository.canAdd/addItem (atau koin pengganti dari
ItemCatalog.byId(id).sellPrice), baru removePendingReward dan flush().
Set _claiming mencegah klaim ganda selagi server lambat, dan reward hanya
dihapus setelah server berhasil. ExpeditionViewModel mengubah exception
menjadi pesan di state dan menonaktifkan tombol selama proses (NFR-ARS-09,
NFR-UX-01).

Rationale: Logika yang butuh lebih dari satu repository ditaruh di use-case,
bukan di repository (NFR-ARS-05, Bab 8), supaya repository tetap hanya mengurus
datanya sendiri dan use-case mudah dites dengan fake repository (Bab 6).

Rejected alternative: Menaruh klaim di ExpeditionRepository. Ditolak karena
repository itu harus mengenal wallet dan inventory; dan mengandalkan tombol
nonaktif di UI saja tidak cukup untuk mencegah klaim ganda.

Consequences: Hanya satu instance use-case yang boleh ada (dirakit di
dependencies.dart) agar guard _claiming berlaku. Kegagalan server tidak
mengubah apa pun sehingga aman dicoba ulang.