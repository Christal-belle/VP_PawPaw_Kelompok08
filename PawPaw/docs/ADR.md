**ADR MODUL A:**
1. blabla
2. blabla

## **ADR MODUL B:** ##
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
1. blabla
2. blabla