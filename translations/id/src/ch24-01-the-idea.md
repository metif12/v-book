# The Idea

Testing menunjukkan bahwa sebuah properti berlaku untuk kasus-kasus yang Anda coba. Formal verification menunjukkan bahwa properti itu berlaku untuk **setiap** eksekusi, dengan menalar program sebagai objek matematis. Bahan-bahannya biasanya spesifikasi (precondition, postcondition, invarian), model semantik program, dan alat yang membuktikan spesifikasi itu terpenuhi - type checker, model checker, SMT solver atau proof assistant.

## Posisi V saat ini

V **tidak memiliki formal verifier**: tidak ada kontrak `requires`/`ensures`, tidak ada loop invariant, tidak ada integrasi SMT, tidak ada proof assistant. Yang dimilikinya adalah sekumpulan pemeriksaan yang menghilangkan seluruh kelas bug saat kompilasi - verifikasi ringan yang Anda dapat tanpa menulis pembuktian:

| Jaminan | Mekanisme |
|---|---|
| Setiap nilai punya tipe | Pengetikan statis, tanpa konversi implisit |
| Tanpa null dereference | Option `?T` |
| Kegagalan ditangani | Result `!T` |
| Himpunan tertutup ditangani | Tipe sum dan `match` yang lengkap |
| Tanpa use after move (opt-in) | `-ownership` |
| Kode spesifik tipe valid | `$if` dengan `$compile_error` |
| Invarian di batas | `assert` dan test |
