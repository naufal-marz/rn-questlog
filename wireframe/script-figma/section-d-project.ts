// Wireframe section D. Project (6 gambar)
// Cara pakai: di Scripter tekan + (script baru), tempel seluruh isi file ini, lalu tekan Run.
// Kalau section ini sudah ada di halaman yang dibuka, isi setiap layarnya ditimpa di tempat yang sama.
// Perubahan yang kamu buat sendiri DI DALAM layar ikut tertimpa. Yang ada di luar layar tidak disentuh.

(async () => { let bersihkan = () => {}; try {
  const NAMA_SECTION = "D. Project"
  const LAYAR_AWAL = "11"
  const WARNA_LATAR = "#EFE7C7" // latar di belakang layar
  const WARNA_LAYAR = "#FFFFFF" // isi layar HP

  // ---------- 1. Alat gambar (sama di setiap section) ----------
  const HITAM = "#1F1F1F", ABU = "#6B6B6B", GARIS = "#E4E4E4", TEPI = "#BDBDBD", MUDA = "#F2F2F2", SEDANG = "#D6D6D6", PUTIH = "#FFFFFF"
  const LEBAR = 360, TINGGI = 800, TEPI_X = 16, ISI = 328
  const KUNCI = "wireframe-tujuan"
  const KUNCI_GERAK = "wireframe-gerak"

  type Induk = FrameNode | SectionNode
  type Gaya = { fill?: string, opacity?: number, stroke?: string, tebal?: number, putus?: boolean, r?: number, nama?: string }
  type GayaTeks = { s?: number, lh?: number, b?: boolean, m?: boolean, c?: string, w?: number, rata?: "LEFT" | "CENTER" | "RIGHT", coret?: boolean, garis?: boolean }

  for (const style of ["Regular", "Medium", "Bold"]) await figma.loadFontAsync({ family: "Inter", style })

  function cat(hex: string, opacity = 1): SolidPaint {
    const n = parseInt(hex.slice(1), 16)
    return { type: "SOLID", color: { r: (n >> 16 & 255) / 255, g: (n >> 8 & 255) / 255, b: (n & 255) / 255 }, opacity }
  }

  function kotak(p: Induk, x: number, y: number, w: number, h: number, g: Gaya = {}): FrameNode {
    const n = figma.createFrame()
    n.name = g.nama || "Kotak"
    n.resize(w, h)
    n.fills = g.fill ? [cat(g.fill, g.opacity === undefined ? 1 : g.opacity)] : []
    n.clipsContent = false
    if (g.stroke) {
      n.strokes = [cat(g.stroke)]
      n.strokeWeight = g.tebal || 1
      n.strokeAlign = "INSIDE"
      if (g.putus) n.dashPattern = [4, 4]
    }
    if (g.r) n.cornerRadius = g.r
    p.appendChild(n)
    n.x = x
    n.y = y
    return n
  }

  function teks(p: Induk, isi: string, x: number, y: number, g: GayaTeks = {}): TextNode {
    const s = g.s || 14
    const n = figma.createText()
    n.fontName = { family: "Inter", style: g.b ? "Bold" : g.m ? "Medium" : "Regular" }
    n.fontSize = s
    n.lineHeight = { unit: "PIXELS", value: g.lh || Math.round(s * 1.4) }
    n.fills = [cat(g.c || HITAM)]
    n.characters = isi
    if (g.coret) n.textDecoration = "STRIKETHROUGH"
    if (g.garis) n.textDecoration = "UNDERLINE"
    if (g.w) {
      n.textAutoResize = "HEIGHT"
      n.resize(g.w, n.height)
      n.textAlignHorizontal = g.rata || "LEFT"
    }
    p.appendChild(n)
    n.x = x
    n.y = y
    return n
  }

  const IKON: { [nama: string]: string } = {
    matahari: '<circle cx="12" cy="12" r="4"/><path d="M12 3v2M12 19v2M3 12h2M19 12h2M5.6 5.6l1.4 1.4M17 17l1.4 1.4M5.6 18.4L7 17M17 7l1.4-1.4"/>',
    kalender: '<rect x="4" y="5" width="16" height="15" rx="2"/><path d="M4 10h16M8 3v4M16 3v4"/>',
    ulang: '<path d="M5 11a7 7 0 0 1 12-4l2 2M19 5v4h-4M19 13a7 7 0 0 1-12 4l-2-2M5 19v-4h4"/>',
    orang: '<circle cx="12" cy="8" r="4"/><path d="M4 20c1-4 4-6 8-6s7 2 8 6"/>',
    cari: '<circle cx="11" cy="11" r="6"/><path d="M16 16l4 4"/>',
    rencana: '<path d="M4 7l2 2 3-4M4 16l2 2 3-4M13 7h7M13 16h7"/>',
    tambah: '<path d="M12 5v14M5 12h14"/>',
    kurang: '<path d="M5 12h14"/>',
    centang: '<path d="M6 12l4 4 8-8"/>',
    kembali: '<path d="M15 5l-7 7 7 7"/>',
    lanjut: '<path d="M9 5l7 7-7 7"/>',
    bawah: '<path d="M6 9l6 6 6-6"/>',
    api: '<path d="M12 3c1 4 6 6 6 11a6 6 0 0 1-12 0c0-2 1-4 2-5 1 2 2 2 2 2 0-3 1-6 2-8z"/>',
    tutup: '<path d="M6 6l12 12M18 6L6 18"/>',
    hapus: '<path d="M5 7h14M10 7V4h4v3M7 7l1 13h8l1-13M10 11v5M14 11v5"/>',
    titik: '<circle cx="12" cy="5" r="1"/><circle cx="12" cy="12" r="1"/><circle cx="12" cy="19" r="1"/>',
    geser: '<path d="M6 9h12M6 15h12"/>',
    kirim: '<path d="M12 19V5M6 11l6-6 6 6"/>',
  }
  function ikon(p: Induk, nama: string, x: number, y: number, s = 20, c = HITAM, tebal = 1.75) {
    const n = figma.createNodeFromSvg(`<svg xmlns="http://www.w3.org/2000/svg" width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="${c}" stroke-width="${tebal}" stroke-linecap="round" stroke-linejoin="round">${IKON[nama]}</svg>`)
    n.name = "Ikon " + nama
    p.appendChild(n)
    n.x = x
    n.y = y
    return n
  }

  // Menandai node agar saat diketuk menuju layar tertentu. "<" berarti kembali.
  // Jika layar tujuannya belum ada, tandanya disimpan dan disambungkan oleh script section berikutnya.
  function ke<T extends SceneNode>(n: T, tujuan: string): T {
    n.setPluginData(KUNCI, tujuan)
    return n
  }

  // ---------- 2. Potongan layar yang dipakai berulang ----------
  function layar(nama: string): FrameNode {
    const f = figma.createFrame()
    f.name = nama
    f.resize(LEBAR, TINGGI)
    f.fills = [cat(WARNA_LAYAR)]
    f.strokes = [cat(HITAM)]
    f.strokeWeight = 1.5
    f.cornerRadius = 24
    f.clipsContent = true
    section.appendChild(f)
    f.x = 80 + daftarLayar.length * (LEBAR + 80)
    f.y = 230
    daftarLayar.push(f)
    teks(f, "09.41", TEPI_X, 8, { s: 11, c: ABU })
    kotak(f, 326, 11, 18, 9, { stroke: ABU, tebal: 1.5, r: 2, nama: "Baterai" })
    return f
  }

  function menuBawah(f: FrameNode, aktif: number) {
    const m = kotak(f, 0, 736, LEBAR, 64, { fill: PUTIH, nama: "Menu bawah" })
    kotak(m, 0, 0, LEBAR, 1, { fill: TEPI, nama: "Garis" })
    const tab: [string, string, string][] = [["matahari", "Hari Ini", "04-1"], ["kalender", "Weekly", "08"], ["ulang", "Habit", "14"], ["orang", "Karakter", "17"]]
    tab.forEach(([ik, label, tujuan], i) => {
      const t = kotak(m, i * 90, 0, 90, 64, { nama: "Tab " + label })
      ikon(t, ik, 34, 12, 22, i === aktif ? HITAM : ABU)
      teks(t, label, 0, 38, { s: 11, b: i === aktif, c: i === aktif ? HITAM : ABU, w: 90, rata: "CENTER" })
      if (i !== aktif) ke(t, tujuan)
    })
  }

  function tombolTambah(f: FrameNode) {
    const b = kotak(f, 290, 668, 54, 54, { fill: HITAM, r: 16, nama: "Tombol tambah cepat" })
    ikon(b, "tambah", 14, 14, 26, PUTIH, 2)
    ke(b, "21")
  }

  function judulBagian(f: Induk, y: number, kiri: string, kanan = "", tujuan = "") {
    teks(f, kiri, TEPI_X, y, { s: 14, b: true })
    if (kanan) {
      const t = teks(f, kanan, TEPI_X + 128, y + 2, { s: 12, c: ABU, w: 200, rata: "RIGHT", garis: !!tujuan })
      if (tujuan) ke(t, tujuan)
    }
    return y + 24
  }

  function kotakCentang(p: Induk, x: number, y: number, isi: boolean, s = 22) {
    const k = kotak(p, x, y, s, s, { fill: isi ? HITAM : PUTIH, stroke: HITAM, tebal: 1.75, r: 6, nama: isi ? "Centang: selesai" : "Centang: belum" })
    if (isi) ikon(k, "centang", (s - 14) / 2, (s - 14) / 2, 14, PUTIH, 2.5)
    return k
  }

  function pil(p: Induk, label: string, x: number, y: number, dipilih = false, h = 32) {
    const k = kotak(p, x, y, 40, h, { fill: dipilih ? HITAM : PUTIH, stroke: dipilih ? HITAM : TEPI, r: 8, nama: "Pilihan " + label })
    const t = teks(k, label, 10, (h - 18) / 2, { s: 12, lh: 18, m: true, c: dipilih ? PUTIH : HITAM })
    k.resize(Math.ceil(t.width) + 20, h)
    return k
  }

  // Beberapa pil berjajar; "pilih" adalah urutan yang aktif (-1 = tidak ada)
  function barisPil(p: Induk, label: string[], x: number, y: number, pilih = -1, h = 32) {
    return label.map((l, i) => {
      const k = pil(p, l, x, y, i === pilih, h)
      x += k.width + 8
      return k
    })
  }

  function tombol(p: Induk, label: string, x: number, y: number, w: number, utama: boolean, tujuan = "") {
    const k = kotak(p, x, y, w, 48, { fill: utama ? HITAM : PUTIH, stroke: HITAM, tebal: 1.75, r: 12, nama: "Tombol " + label })
    teks(k, label, 0, 14, { s: 14, lh: 20, b: true, c: utama ? PUTIH : HITAM, w, rata: "CENTER" })
    if (tujuan) ke(k, tujuan)
    return k
  }

  function baris(f: Induk, y: number, h: number, nama: string) {
    const r = kotak(f, TEPI_X, y, ISI, h, { nama })
    kotak(r, 0, h - 1, ISI, 1, { fill: GARIS, nama: "Garis" })
    return r
  }

  function tombolHabit(p: Induk, x: number, y: number, tanda: "tambah" | "kurang", aktif: boolean) {
    const k = kotak(p, x, y, 36, 36, { fill: aktif ? HITAM : PUTIH, stroke: HITAM, tebal: 1.75, r: 10, nama: "Tombol " + (tanda === "tambah" ? "+" : "-") })
    ikon(k, tanda, 9, 9, 18, aktif ? PUTIH : HITAM, 2)
  }

  function kepalaPanduan(f: FrameNode, judul: string, langkah: number, total: number, tanya: string, bantu: string, tujuanLewati: string, labelLewati = "Lewati") {
    ke(ikon(f, "kembali", TEPI_X - 4, 40, 24), "<")
    teks(f, judul, 80, 42, { s: 15, b: true, w: 200, rata: "CENTER" })
    ke(teks(f, labelLewati, 284, 44, { s: 12, c: ABU, w: 60, rata: "RIGHT" }), tujuanLewati)
    const w = (ISI - 6 * (total - 1)) / total
    for (let i = 0; i < total; i++) kotak(f, TEPI_X + i * (w + 6), 78, w, 4, { fill: i < langkah ? HITAM : SEDANG, r: 2, nama: "Langkah " + (i + 1) })
    teks(f, `Langkah ${langkah} dari ${total}`, TEPI_X, 98, { s: 12, c: ABU })
    teks(f, tanya, TEPI_X, 116, { s: 20, b: true })
    teks(f, bantu, TEPI_X, 146, { s: 12, c: ABU, w: ISI })
    return 182
  }

  // ---------- 3. Section ----------
  const hal = figma.currentPage
  let section = figma.createSection()
  bersihkan = () => section.remove() // dipakai kalau script gagal di tengah jalan
  section.name = NAMA_SECTION
  section.fills = [cat(WARNA_LATAR)]
  const daftarLayar: FrameNode[] = []

  // Judul section: kotak hitam, tulisan tebal dan garis tepi mengikuti warna latar
  const judul = kotak(section, 80, 60, 100, 92, { fill: HITAM, r: 14, nama: "Judul section" })
  const tulisan = teks(judul, NAMA_SECTION, 32, 18, { s: 40, lh: 56, b: true, c: WARNA_LATAR })
  judul.resize(Math.ceil(tulisan.width) + 64, 92)
  kotak(judul, 6, 6, judul.width - 12, 80, { stroke: WARNA_LATAR, tebal: 2.5, r: 9, nama: "Garis tepi" })
  let bawah = 0
  for (const n of hal.children) if (n !== section) bawah = Math.max(bawah, n.y + n.height)
  section.x = 0
  section.y = bawah ? bawah + 200 : 0

  // ---------- 4. Layar ----------
  let y = 0

  function duaTombol(f: FrameNode, kiri: string, keKiri: string, kanan: string, keKanan: string) {
    tombol(f, kiri, TEPI_X, 736, 104, false, keKiri)
    tombol(f, kanan, 130, 736, 214, true, keKanan)
  }

  function batang(p: Induk, x: number, y: number, w: number, isi: number) {
    const b = kotak(p, x, y, w, 6, { fill: SEDANG, r: 3, nama: "Batang kemajuan" })
    if (isi) kotak(b, 0, 0, w * isi, 6, { fill: HITAM, r: 3, nama: "Kemajuan" })
  }

  function isian(f: FrameNode, y: number, label: string, isi: string, aktif: boolean) {
    teks(f, label, TEPI_X, y, { s: 12, c: ABU })
    const k = kotak(f, TEPI_X, y + 20, ISI, 48, { stroke: aktif ? HITAM : TEPI, tebal: aktif ? 1.75 : 1.5, r: 12, nama: "Isian " + label })
    const t = teks(k, isi, 14, 14, { s: 14, lh: 20, m: true })
    if (aktif) kotak(k, 16 + Math.ceil(t.width), 14, 1.5, 20, { fill: HITAM, nama: "Kursor" })
    return y + 84
  }

  function tambahPutus(f: FrameNode, y: number, label: string, h = 44) {
    const k = kotak(f, TEPI_X, y, ISI, h, { stroke: ABU, tebal: 1.5, putus: true, r: 12, nama: label })
    ikon(k, "tambah", 12, (h - 18) / 2, 18, ABU)
    teks(k, label, 38, (h - 20) / 2, { s: 14, lh: 20, c: ABU })
    return y + h
  }

  // 11 Project
  const f11 = layar("11 Project")
  teks(f11, "Weekly", TEPI_X, 38, { s: 24, b: true })
  const buat = ke(pil(f11, "Buat Project", 0, 40), "12-1")
  buat.x = LEBAR - TEPI_X - buat.width
  const seg = kotak(f11, TEPI_X, 82, ISI, 38, { fill: MUDA, r: 10, nama: "Pilihan Minggu | Project" })
  const segA = ke(kotak(seg, 3, 3, 160, 32, { r: 8, nama: "Minggu" }), "08")
  teks(segA, "Minggu", 0, 7, { s: 13, lh: 18, m: true, c: ABU, w: 160, rata: "CENTER" })
  const segB = kotak(seg, 165, 3, 160, 32, { fill: HITAM, r: 8, nama: "Project (aktif)" })
  teks(segB, "Project", 0, 7, { s: 13, lh: 18, b: true, c: PUTIH, w: 160, rata: "CENTER" })

  y = judulBagian(f11, 134, "Sedang berjalan", "3")
  const project: [string, string, number, number, string][] = [
    ["Laporan akhir tahun", "Kerja · tenggat Kam, 31 Des", 1, 4, "Kumpulkan data penjualan"],
    ["Skripsi", "Kuliah · tenggat 30 Jun 2027", 3, 11, "Tulis latar belakang"],
    ["Website portofolio", "Hobi · tanpa tenggat", 2, 5, "Pilih 3 karya terbaik"],
  ]
  for (const [nama, ket, beres, semua, lanjut] of project) {
    const k = ke(kotak(f11, TEPI_X, y + 4, ISI, 132, { stroke: TEPI, r: 12, nama: "Project: " + nama }), "13")
    teks(k, nama, 14, 12, { s: 15, lh: 20, b: true })
    teks(k, ket, 14, 34, { s: 12, c: ABU })
    ikon(k, "lanjut", 296, 14, 18, ABU)
    batang(k, 14, 62, 300, beres / semua)
    teks(k, `${beres} dari ${semua} tugas`, 14, 74, { s: 12, c: ABU })
    teks(k, Math.round(beres / semua * 100) + "%", 214, 74, { s: 12, m: true, w: 100, rata: "RIGHT" })
    const n = kotak(k, 8, 96, 312, 28, { fill: MUDA, r: 8, nama: "Langkah berikutnya" })
    teks(n, "Berikutnya:", 8, 5, { s: 12, lh: 18, c: ABU })
    teks(n, lanjut, 78, 5, { s: 12, lh: 18, m: true })
    y += 144
  }
  const lipat = kotak(f11, TEPI_X, y + 12, 200, 24, { nama: "Project selesai (terlipat)" })
  ikon(lipat, "lanjut", -2, 3, 16)
  teks(lipat, "Selesai (1)", 18, 2, { s: 14, b: true })
  tombolTambah(f11)
  menuBawah(f11, 1)

  // 12-1 Buat Project: tujuan
  const f121 = layar("12-1 Buat Project: tujuan")
  y = kepalaPanduan(f121, "Buat Project", 1, 4, "Apa hasil akhirnya?", "Tulis seperti sudah selesai, supaya arahnya jelas.", "11", "Batal")
  y = isian(f121, y + 4, "Nama project", "Skripsi", false)
  y = isian(f121, y, "Hasil akhir", "Lulus sidang skripsi", true)
  teks(f121, "Kategori", TEPI_X, y, { s: 12, c: ABU })
  barisPil(f121, ["Kuliah", "Kerja", "Diri", "Hobi"], TEPI_X, y + 22, 0, 36)
  y = judulBagian(f121, y + 82, "Contoh hasil akhir")
  for (const c of ["Presentasi klien disetujui", "Website portofolio sudah online", "Sudah pindah ke kos baru"]) {
    const r = baris(f121, y, 36, "Contoh: " + c)
    teks(r, c, 0, 8, { s: 13, lh: 18, c: ABU })
    y += 36
  }
  tombol(f121, "Lanjut", TEPI_X, 736, ISI, true, "12-2")

  // 12-2 Buat Project: tenggat
  const f122 = layar("12-2 Buat Project: tenggat")
  y = kepalaPanduan(f122, "Buat Project", 2, 4, "Kapan harus selesai?", "Boleh dikosongkan kalau belum tahu.", "11", "Batal")
  barisPil(f122, ["Tanpa tenggat", "Pilih tanggal"], TEPI_X, y + 4, 1, 36)
  const kal = kotak(f122, TEPI_X, y + 56, ISI, 300, { stroke: TEPI, r: 12, nama: "Kalender" })
  ikon(kal, "kembali", 12, 13, 18)
  teks(kal, "Juni 2027", 64, 12, { s: 14, lh: 20, b: true, w: 200, rata: "CENTER" })
  ikon(kal, "lanjut", 298, 13, 18)
  const sel = 44
  ;["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"].forEach((h, i) => teks(kal, h, 10 + i * sel, 46, { s: 11, lh: 16, c: ABU, w: sel, rata: "CENTER" }))
  for (let t = 1; t <= 30; t++) { // 1 Juni 2027 jatuh pada hari Selasa
    const kolom = t % 7, brs = Math.floor(t / 7), pilih = t === 30
    const d = kotak(kal, 10 + kolom * sel + 4, 72 + brs * 44, 36, 36, { fill: pilih ? HITAM : undefined, r: 18, nama: "Tanggal " + t })
    teks(d, String(t), 0, 8, { s: 14, lh: 20, b: pilih, c: pilih ? PUTIH : HITAM, w: 36, rata: "CENTER" })
  }
  const ringkas = kotak(f122, TEPI_X, y + 372, ISI, 60, { fill: MUDA, r: 12, nama: "Tenggat terpilih" })
  ikon(ringkas, "kalender", 14, 19, 22)
  teks(ringkas, "Rabu, 30 Juni 2027", 48, 11, { s: 14, m: true })
  teks(ringkas, "27 minggu lagi", 48, 31, { s: 12, c: ABU })
  duaTombol(f122, "Kembali", "12-1", "Lanjut", "12-3")

  // 12-3 Buat Project: milestone
  const f123 = layar("12-3 Buat Project: milestone")
  y = kepalaPanduan(f123, "Buat Project", 3, 4, "Apa saja bagian besarnya?", "Tulis 2 sampai 5 milestone, urut dari yang pertama.", "11", "Batal")
  y = judulBagian(f123, y, "Milestone", "4 dari 5")
  ;["Bab 1", "Bab 2", "Bab 3", "Sidang"].forEach((nama, i) => {
    const k = kotak(f123, TEPI_X, y + 4, ISI, 52, { stroke: TEPI, r: 12, nama: "Milestone: " + nama })
    const n = kotak(k, 12, 13, 26, 26, { fill: HITAM, r: 13, nama: "Nomor" })
    teks(n, String(i + 1), 0, 4, { s: 13, lh: 18, b: true, c: PUTIH, w: 26, rata: "CENTER" })
    teks(k, nama, 50, 16, { s: 14, lh: 20, m: true })
    ikon(k, "tutup", 258, 17, 18, ABU)
    ikon(k, "geser", 294, 16, 20, ABU)
    y += 60
  })
  y = tambahPutus(f123, y + 4, "Tulis milestone lain", 48)
  const tips = kotak(f123, TEPI_X, y + 20, ISI, 78, { fill: MUDA, r: 12, nama: "Penjelasan milestone" })
  teks(tips, "Apa itu milestone?", 14, 12, { s: 13, lh: 18, b: true })
  teks(tips, "Tahap besar yang hasilnya bisa dilihat, misalnya satu bab yang sudah dikumpulkan.", 14, 32, { s: 12, c: ABU, w: 300 })
  duaTombol(f123, "Kembali", "12-2", "Lanjut", "12-4")

  // 12-4 Buat Project: tugas kecil
  const f124 = layar("12-4 Buat Project: tugas kecil")
  y = kepalaPanduan(f124, "Buat Project", 4, 4, "Apa langkah pertamanya?", "Tulis tugas kecil yang bisa selesai dalam 1 hari.", "11", "Batal")
  y = judulBagian(f124, y, "1. Bab 1", "5 tugas")
  const langkah: [string, string][] = [
    ["Tentukan judul", "Mudah"],
    ["Cari 5 jurnal", "Sedang"],
    ["Susun kerangka bab 1", "Sedang"],
    ["Tulis latar belakang", "Sulit"],
    ["Revisi bab 1", "Sedang"],
  ]
  for (const [nama, sulit] of langkah) {
    const r = baris(f124, y, 46, "Tugas: " + nama)
    teks(r, nama, 0, 13, { s: 14, lh: 20, m: true })
    const p = pil(r, sulit, 0, 8, false, 30)
    p.x = ISI - 28 - p.width
    ikon(r, "tutup", 310, 14, 18, ABU)
    y += 46
  }
  y = tambahPutus(f124, y + 12, "Tulis tugas berikutnya", 48)
  y = judulBagian(f124, y + 22, "Milestone lain", "Boleh diisi nanti")
  ;["2. Bab 2", "3. Bab 3", "4. Sidang"].forEach(nama => {
    const r = baris(f124, y, 40, "Milestone: " + nama)
    teks(r, nama, 0, 10, { s: 14, lh: 20, c: ABU })
    ikon(r, "lanjut", 310, 11, 18, ABU)
    y += 40
  })
  duaTombol(f124, "Kembali", "12-3", "Buat project", "13")

  // 13 Detail Project
  const f13 = layar("13 Detail Project")
  ke(ikon(f13, "kembali", TEPI_X - 4, 34, 24), "11")
  teks(f13, "Detail Project", 80, 36, { s: 15, b: true, w: 200, rata: "CENTER" })
  ikon(f13, "titik", 322, 35, 22, HITAM, 2.5)
  teks(f13, "Skripsi", TEPI_X, 68, { s: 22, lh: 30, b: true })
  teks(f13, "Kuliah · tenggat Rab, 30 Jun 2027", TEPI_X, 98, { s: 12, c: ABU })
  teks(f13, "Hasil akhir: lulus sidang skripsi", TEPI_X, 116, { s: 12, c: ABU })
  batang(f13, TEPI_X, 144, ISI, 3 / 11)
  teks(f13, "3 dari 11 tugas selesai", TEPI_X, 156, { s: 12, c: ABU })
  teks(f13, "27%", 244, 156, { s: 12, b: true, w: 100, rata: "RIGHT" })

  const nx = ke(kotak(f13, TEPI_X, 184, ISI, 78, { fill: MUDA, stroke: HITAM, tebal: 1.75, r: 12, nama: "Langkah berikutnya" }), "22")
  teks(nx, "Langkah berikutnya", 14, 9, { s: 11, lh: 16, m: true, c: ABU })
  kotakCentang(nx, 14, 35, false)
  teks(nx, "Tulis latar belakang", 48, 28, { s: 15, lh: 20, b: true })
  teks(nx, "Bab 1 · hari ini · sub-tugas 2/5", 48, 50, { s: 12, c: ABU })
  ikon(nx, "lanjut", 298, 30, 18, ABU)
  const kirim = ke(kotak(f13, TEPI_X, 272, ISI, 40, { fill: HITAM, r: 10, nama: "Tombol Kirim ke minggu ini" }), "08")
  teks(kirim, "Kirim 1 tugas ke minggu ini", 0, 11, { s: 13, lh: 18, b: true, c: PUTIH, w: ISI, rata: "CENTER" })

  y = judulBagian(f13, 328, "Milestone", "0 dari 4 selesai")
  function milestone(nama: string, ket: string, buka: boolean) {
    const r = baris(f13, y, 40, "Milestone: " + nama)
    ikon(r, buka ? "bawah" : "lanjut", -2, 11, 18)
    teks(r, nama, 22, 10, { s: 14, lh: 20, b: true })
    teks(r, ket, 128, 11, { s: 12, c: ABU, w: 200, rata: "RIGHT" })
    y += 40
  }
  milestone("Bab 1", "3 dari 5 tugas", true)
  const isi13: [string, string, boolean][] = [
    ["Tentukan judul", "", true],
    ["Cari 5 jurnal", "", true],
    ["Susun kerangka bab 1", "", true],
    ["Tulis latar belakang", "Hari ini", false],
    ["Revisi bab 1", "Belum dijadwalkan", false],
  ]
  for (const [nama, ket, beres] of isi13) {
    const r = kotak(f13, 38, y, 306, 34, { nama: "Tugas: " + nama })
    kotakCentang(r, 0, 8, beres, 18)
    teks(r, nama, 28, 7, { s: 14, lh: 20, m: !beres, c: beres ? ABU : HITAM, coret: beres })
    if (ket) teks(r, ket, 176, 8, { s: 12, c: ABU, w: 130, rata: "RIGHT" })
    ke(r, "22")
    y += 34
  }
  const tb = ke(kotak(f13, 38, y, 306, 36, { nama: "Tambah tugas" }), "21")
  ikon(tb, "tambah", 0, 9, 18)
  teks(tb, "Tambah tugas", 28, 8, { s: 13, lh: 20, m: true })
  kotak(tb, 0, 35, 306, 1, { fill: GARIS, nama: "Garis" })
  y += 38
  milestone("Bab 2", "0 dari 6 tugas", false)
  milestone("Bab 3", "Belum ada tugas", false)
  milestone("Sidang", "Belum ada tugas", false)
  tambahPutus(f13, y + 12, "Tambah milestone", 40)

  // ---------- 5. Timpa section lama, kalau ada ----------
  // Bingkai layar lama dipertahankan (letak dan tautannya tetap), hanya isinya yang diganti.
  const nomor = (n: SceneNode) => n.name.split(" ")[0]
  const layarLama = (s: SectionNode, no: string) => s.children.find(c => c.type === "FRAME" && nomor(c) === no && c.findAll(x => x.getPluginData(KUNCI) !== "").length > 0) as FrameNode | undefined
  const adaLayar = (s: SectionNode) => daftarLayar.some(f => !!layarLama(s, nomor(f)))
  const dipilih = figma.currentPage.selection.filter(n => n.type === "SECTION" && n !== section) as SectionNode[]
  const senama = hal.children.filter(n => n.type === "SECTION" && n !== section && n.name === NAMA_SECTION) as SectionNode[]
  const calonLama = [...dipilih, ...senama].filter(adaLayar)
  const lama = calonLama[0]
  let catatan = "section baru dibuat"
  if (lama) {
    const sementara = section
    const pasangan = daftarLayar.map(f => ({ baru: f, asal: layarLama(lama, nomor(f)) }))
    const letak = pasangan.filter(p => p.asal).map(p => p.asal as FrameNode)
    const kiri = Math.min(...letak.map(f => f.x)), atas = letak[0].y
    const ditambah = pasangan.filter(p => !p.asal)
    const satuBaris = letak.every(f => Math.abs(f.y - atas) < 1)
    pasangan.forEach(({ baru, asal }, i) => {
      if (asal) {
        const usang = asal.children.slice()
        for (const n of baru.children.slice()) {
          const x = n.x, y = n.y
          asal.appendChild(n)
          n.x = x
          n.y = y
        }
        for (const n of usang) n.remove()
        asal.name = baru.name
        daftarLayar[i] = asal
      } else lama.appendChild(baru)
    })
    // Kalau ada layar tambahan: sisipkan sesuai urutan, atau taruh di ujung kanan bila letaknya sudah diatur sendiri.
    if (ditambah.length && satuBaris) daftarLayar.forEach((f, i) => { f.x = kiri + i * (LEBAR + 80); f.y = atas })
    else {
      let kanan = Math.max(...letak.map(f => f.x)) + LEBAR + 80
      for (const { baru } of ditambah) { baru.x = kanan; baru.y = atas; kanan += LEBAR + 80 }
    }
    section = lama
    sementara.remove()
    catatan = "section lama ditimpa di tempat"
    if (senama.length > 1) catatan += `. Ada ${senama.length} section bernama sama, hanya satu yang ditimpa`
  }
  bersihkan = () => {}

  // ---------- 6. Sambungkan tombol antar layar ----------
  async function sambungkan() {
    // Semua section di halaman ini diperiksa, supaya tombol di section lama ikut tersambung ke layar baru.
    const semua = hal.children.filter(n => n.type === "SECTION") as SectionNode[]
    const cari = (tujuan: string, asal: SectionNode) => {
      const cocok = (s: SectionNode) => s.children.find(c => c.type === "FRAME" && c.name.split(" ")[0] === tujuan)
      const urut = [asal, section, ...semua.slice().reverse()]
      for (const s of urut) { const c = cocok(s); if (c) return c }
      return undefined
    }
    let jadi = 0
    const menunggu = new Set<string>()
    for (const s of semua) {
      for (const n of s.findAll(x => x.getPluginData(KUNCI) !== "")) {
        const tujuan = n.getPluginData(KUNCI)
        const target = tujuan === "<" ? undefined : cari(tujuan, s)
        if (tujuan !== "<" && !target) { menunggu.add(tujuan); continue }
        const aksi: any = target
          ? { type: "NODE", destinationId: target.id, navigation: "NAVIGATE", transition: null, preserveScrollPosition: false }
          : { type: "BACK" }
        const pasang = async (a: any, pemicu: string) => {
          const reaksi: any = [{ action: a, actions: [a], trigger: { type: pemicu } }]
          const node: any = n
          if (node.setReactionsAsync) await node.setReactionsAsync(reaksi)
          else node.reactions = reaksi
        }
        const arah = n.getPluginData(KUNCI_GERAK)
        try {
          if (!arah) throw "klik"
          // Geser (drag) ke kiri atau kanan
          await pasang({ ...aksi, transition: { type: "PUSH", direction: arah, matchLayers: false, duration: 0.3, easing: { type: "EASE_OUT" } } }, "ON_DRAG")
        } catch (e) { await pasang(aksi, "ON_CLICK") }
        jadi++
      }
    }
    return { jadi, menunggu: Array.from(menunggu).sort() }
  }

  const perluLebar = Math.max(80 + daftarLayar.length * (LEBAR + 80), ...daftarLayar.map(f => f.x + LEBAR + 80)), perluTinggi = Math.max(TINGGI + 310, ...daftarLayar.map(f => f.y + TINGGI + 80))
  if (!lama) section.resizeWithoutConstraints(perluLebar, perluTinggi)
  else section.resizeWithoutConstraints(Math.max(section.width, ...daftarLayar.map(f => f.x + LEBAR + 80)), Math.max(section.height, ...daftarLayar.map(f => f.y + TINGGI + 80)))
  const hasil = await sambungkan()
  try {
    const awal = daftarLayar.find(f => f.name.startsWith(LAYAR_AWAL))
    const titik: any[] = (hal as any).flowStartingPoints
    if (awal && !titik.some(t => t.nodeId === awal.id)) (hal as any).flowStartingPoints = [...titik, { nodeId: awal.id, name: NAMA_SECTION }]
  } catch (e) { /* tidak penting: titik mulai bisa dipilih manual */ }
  hal.selection = [section]
  figma.viewport.scrollAndZoomIntoView([section])
  figma.notify(`${NAMA_SECTION}: ${daftarLayar.length} layar jadi, ${hasil.jadi} tombol tersambung, ${catatan}.`, { timeout: 8000 })
  console.log("Tombol yang menunggu section lain, menuju layar: " + (hasil.menunggu.join(", ") || "tidak ada"))
} catch (e) {
  bersihkan()
  figma.notify("Script berhenti: " + ((e as any).message || e), { timeout: 20000 })
  console.error(e)
} })()
