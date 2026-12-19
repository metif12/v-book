# Function Types

- Tidak ada `reduce` pada array - pakai loop atau helper Anda sendiri.
- Daftar tangkapan wajib: memakai variabel luar tanpa mendaftarkannya adalah compile error.
- Tangkapan adalah salinan, jadi untuk berbagi state tangkaplah sesuatu yang mirip referensi (array atau map) atau pakai struct dengan metode.
- Tipe fungsi berlaku sebagai parameter, field struct dan tipe kembalian - begitulah callback dibangun.
- Nilai tangkapan closure hidup selama closure-nya, bahkan setelah fungsi yang membuatnya return.
