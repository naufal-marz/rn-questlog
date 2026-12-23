// Wireframe section B. Hari Ini dan tugas (9 gambar)
// Cara pakai: di Scripter tekan + (script baru), tempel seluruh isi file ini, lalu tekan Run.
// Kalau section ini sudah ada di halaman yang dibuka, isi setiap layarnya ditimpa di tempat yang sama.
// Perubahan yang kamu buat sendiri DI DALAM layar ikut tertimpa. Yang ada di luar layar tidak disentuh.

(async () => { let bersihkan = () => {}; try {
  const NAMA_SECTION = "B. Hari Ini dan tugas"
  const NAMA_LAMA: string[] = [] // nama section di versi sebelumnya
  const LAYAR_AWAL = "05-1"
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
    ide: '<path d="M9 18h6M10 21h4M8.500 14.500a6 6 0 1 1 7 0c-.5.5-.5 1.500-.5 3.500H9c0-2 0-3-.5-3.500z"/>',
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
    f.y = 100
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

  function kepalaPanduan(f: FrameNode, judul: string, langkah: number, total: number, tanya: string, bantu: string, tujuanLewati: string) {
    ke(ikon(f, "kembali", TEPI_X - 4, 40, 24), "<")
    teks(f, judul, 80, 42, { s: 15, b: true, w: 200, rata: "CENTER" })
    ke(teks(f, "Lewati", 284, 44, { s: 12, c: ABU, w: 60, rata: "RIGHT" }), tujuanLewati)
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
  let bawah = 0
  for (const n of hal.children) if (n !== section) bawah = Math.max(bawah, n.y + n.height)
  section.x = 0
  section.y = bawah ? bawah + 200 : 0

  // ---------- 4. Layar ----------
  function kartuKarakter(f: FrameNode, level: string, xp: string, isi: number, streak: string, quest: string, turun = 0) {
    const k = kotak(f, TEPI_X, 96 + turun, ISI, 72, { fill: MUDA, r: 12, nama: "Kartu karakter" })
    const a = kotak(k, 12, 14, 44, 44, { fill: SEDANG, r: 22, nama: "Gambar karakter" })
    ikon(a, "orang", 11, 11, 22)
    teks(k, level, 68, 10, { s: 13, b: true })
    teks(k, xp, 196, 11, { s: 12, w: 120, rata: "RIGHT" })
    const b = kotak(k, 68, 33, 248, 6, { fill: SEDANG, r: 3, nama: "Batang XP" })
    if (isi) kotak(b, 0, 0, 248 * isi, 6, { fill: HITAM, r: 3, nama: "XP terisi" })
    ikon(k, "api", 67, 46, 14)
    teks(k, streak, 84, 45, { s: 12, c: ABU })
    teks(k, quest, 196, 45, { s: 12, c: ABU, w: 120, rata: "RIGHT" })
    ke(k, "17")
  }

  function kepalaHariIni(f: FrameNode) {
    teks(f, "Rabu, 23 Desember", TEPI_X, 36, { s: 12, c: ABU })
    teks(f, "Hari Ini", TEPI_X, 52, { s: 24, b: true })
    ke(ikon(f, "rencana", 282, 54, 24), "05-1")
    ke(ikon(f, "cari", 320, 54, 24), "07")
  }

  function tugas(f: Induk, y: number, nama: string, ket: string, o: { selesai?: boolean, label?: string } = {}) {
    const r = baris(f, y, 49, "Tugas: " + nama)
    ke(r, "22")
    kotakCentang(r, 0, 13, !!o.selesai)
    teks(r, nama, 34, 5, { s: 14, m: !o.selesai, c: o.selesai ? ABU : HITAM, coret: o.selesai })
    teks(r, ket, 34, 25, { s: 12, c: ABU })
    if (o.label) {
      const k = kotak(r, 200, 14, 40, 20, { stroke: ABU, r: 10, nama: "Label questline" })
      const t = teks(k, o.label, 8, 2, { s: 11, lh: 16 })
      k.resize(Math.ceil(t.width) + 16, 20)
      k.x = ISI - k.width
      ke(k, "13")
    }
    return y + 49
  }

  function habit(f: Induk, y: number, nama: string, ket: string, tombolnya: ["tambah" | "kurang", boolean][]) {
    // Dua tombol disusun atas bawah seperti di layar 14: + di atas, - di bawah
    const dua = tombolnya.length > 1, tinggi = dua ? 76 : 48, geser = dua ? 14 : 0
    const r = baris(f, y, tinggi, "Habit: " + nama)
    teks(r, nama, 0, 5 + geser, { s: 14, m: true })
    teks(r, ket, 0, 25 + geser, { s: 12, c: ABU })
    if (dua) tombolnya.forEach(([t, aktif], i) => {
      const k = kotak(r, ISI - 40, 4 + i * 36, 40, 32, { fill: aktif ? HITAM : PUTIH, stroke: HITAM, tebal: 1.75, r: 10, nama: "Tombol " + (t === "tambah" ? "+" : "-") })
      ikon(k, t, 11, 7, 18, aktif ? PUTIH : HITAM, 2)
    })
    else tombolHabit(r, ISI - 38, 6, tombolnya[0][0], tombolnya[0][1])
    return y + tinggi
  }

  // "turun" menggeser isi ke bawah, dipakai saat layar ditarik untuk refresh
  function isiHariIni(f: FrameNode, turun = 0) {
    kepalaHariIni(f)
    kartuKarakter(f, "Lv 4 Novice", "120 / 400 XP", 0.3, "5 hari", "Daily Quest 2/3", turun)
    let y = judulBagian(f, 176 + turun, "Fokus", "1 dari 3 selesai")
    y = tugas(f, y, "Tulis latar belakang", "Sub-tugas 2/5 · tenggat Jum", { label: "Skripsi" })
    y = tugas(f, y, "Kirim laporan mingguan", "Kerja · sedang, 25 XP")
    y = tugas(f, y, "Bayar tagihan internet", "Selesai · +10 XP", { selesai: true })
    y = judulBagian(f, y + 7, "Terlambat", "1")
    y = tugas(f, y, "Balas email dosen", "Kuliah · tenggat kemarin")
    y = judulBagian(f, y + 7, "Tugas lain", "1")
    y = tugas(f, y, "Pesan tiket kereta", "Diri · tenggat besok")
    y = judulBagian(f, y + 7, "Habit hari ini", "Lihat semua", "14")
    y = habit(f, y, "Membaca", "Latihan · streak 4", [["tambah", false]])
    y = habit(f, y, "Minum obat", "Ikrar · streak 12", [["tambah", true], ["kurang", false]])
    const s = kotak(f, TEPI_X, y + 8, 200, 24, { nama: "Selesai (terlipat)" })
    ikon(s, "lanjut", -2, 3, 16)
    teks(s, "Selesai (1)", 18, 2, { s: 14, b: true })
  }

  // 04-1 Hari Ini, terisi
  const f41 = layar("04-1 Hari Ini: terisi")
  isiHariIni(f41)
  // Menarik judul ke bawah menuju 04-3
  ke(kotak(f41, 0, 30, 270, 62, { nama: "Area tarik ke bawah" }), "04-3").setPluginData(KUNCI_GERAK, "BOTTOM")
  tombolTambah(f41)
  menuBawah(f41, 0)

  // 04-2 Hari Ini, kosong
  const f42 = layar("04-2 Hari Ini: kosong")
  kepalaHariIni(f42)
  kartuKarakter(f42, "Lv 1 Novice", "0 / 50 XP", 0, "0 hari", "Daily Quest 0/3")
  const g = kotak(f42, 132, 220, 96, 96, { stroke: TEPI, tebal: 1.5, putus: true, r: 48, nama: "Tempat ilustrasi" })
  ikon(g, "matahari", 30, 30, 36, ABU)
  teks(f42, "Apa satu hal terpenting\nhari ini?", TEPI_X, 336, { s: 20, lh: 28, b: true, w: ISI, rata: "CENTER" })
  const isian = ke(kotak(f42, TEPI_X, 408, ISI, 48, { stroke: TEPI, tebal: 1.5, r: 12, nama: "Isian tugas" }), "21")
  teks(isian, "Tulis satu tugas...", 14, 14, { s: 14, lh: 20, c: ABU })
  teks(f42, "atau", TEPI_X, 468, { s: 12, c: ABU, w: ISI, rata: "CENTER" })
  tombol(f42, "Rencanakan Hari Ini", TEPI_X, 496, ISI, true, "05-1")
  tombol(f42, "Ambil dari Papan Quest", TEPI_X, 554, ISI, false, "06")
  tombolTambah(f42)
  menuBawah(f42, 0)

  // 04-3 Hari Ini, sedang ditarik ke bawah untuk refresh
  const f43 = layar("04-3 Hari Ini: tarik untuk refresh")
  isiHariIni(f43, 60)
  const segar = ke(kotak(f43, TEPI_X, 98, ISI, 46, { nama: "Sedang menyinkronkan (ketuk untuk selesai)" }), "04-1")
  const bulat = kotak(segar, 88, 5, 36, 36, { fill: PUTIH, stroke: TEPI, tebal: 1.5, r: 18, nama: "Lingkaran putar" })
  ikon(bulat, "ulang", 8, 8, 20, HITAM, 2)
  teks(segar, "Menyinkronkan...", 134, 13, { s: 13, lh: 20, m: true })
  tombolTambah(f43)
  menuBawah(f43, 0)

  // Kotak petunjuk pertama kali: ikon lampu, judul, kalimat, dan panah ke atas menuju bagian yang disorot
  function kotakPetunjuk(f: FrameNode, y: number, t: number, panahX: number, judul: string, kalimat: string, tujuan: string) {
    const panah = figma.createNodeFromSvg(`<svg xmlns="http://www.w3.org/2000/svg" width="28" height="14" viewBox="0 0 28 14"><path d="M0 14h28L14 0z" fill="${PUTIH}"/></svg>`)
    panah.name = "Panah"
    f.appendChild(panah)
    panah.x = panahX - 14
    panah.y = y - 13
    const k = kotak(f, TEPI_X, y, ISI, t, { fill: PUTIH, r: 20, nama: "Kotak petunjuk" })
    const lampu = kotak(k, 16, 16, 36, 36, { fill: MUDA, r: 18, nama: "Tempat ikon" })
    ikon(lampu, "ide", 8, 8, 20)
    teks(k, judul, 62, 22, { s: 16, lh: 24, b: true })
    teks(k, kalimat, 16, 62, { s: 13, lh: 19, c: ABU, w: 296 })
    tombol(k, "Mengerti", 16, t - 64, 296, true, tujuan)
    return k
  }
  // Latar di balik petunjuk: tidak bisa diketuk, diredupkan. Mengetuk bagian redup menutup petunjuk.
  function redupkan(f: FrameNode, tujuan: string) {
    for (const n of f.findAll(x => x.getPluginData(KUNCI) !== "")) n.setPluginData(KUNCI, "")
    ke(kotak(f, 0, 0, LEBAR, TINGGI, { fill: "#000000", opacity: 0.6, nama: "Latar redup (ketuk untuk lewati)" }), tujuan)
  }

  // 04-4 Petunjuk pertama kali: muncul setelah tugas pertama selesai, jadi Daily Quest baru 1/3
  const f44 = layar("04-4 Petunjuk: Daily Quest")
  kepalaHariIni(f44)
  const kartuBaru = () => kartuKarakter(f44, "Lv 1 Novice", "25 / 50 XP", 0.5, "0 hari", "Daily Quest 1/3")
  kartuBaru()
  let y44 = judulBagian(f44, 176, "Fokus")
  y44 = tugas(f44, y44, "Kirim laporan mingguan", "Selesai · +25 XP", { selesai: true })
  y44 = tugas(f44, y44, "Tulis latar belakang", "Kuliah · tenggat Jum")
  y44 = tugas(f44, y44, "Bayar tagihan internet", "Diri · mudah, 10 XP")
  tombolTambah(f44)
  menuBawah(f44, 0)
  redupkan(f44, "04-1")
  // Kartu karakter tetap terang, dengan tepi putih di sekelilingnya
  kotak(f44, 8, 88, 344, 88, { fill: PUTIH, r: 18, nama: "Sorotan" })
  kartuBaru()
  for (const n of f44.findAll(x => x.getPluginData(KUNCI) === "17")) n.setPluginData(KUNCI, "")
  const p44 = kotakPetunjuk(f44, 218, 292, 292, "Daily Quest", "Selesaikan 3 tugas hari ini untuk bonus 30 XP dan menjaga Api semangat.", "04-1")
  // Tiga langkah menuju hadiah: satu sudah selesai
  const jalur = kotak(p44, 16, 114, 296, 100, { fill: MUDA, r: 14, nama: "Kemajuan Daily Quest" })
  kotak(jalur, 40, 35, 206, 2, { fill: TEPI, nama: "Garis" })
  for (let i = 0; i < 3; i++) {
    const n = kotak(jalur, 22 + i * 66, 20, 32, 32, { fill: i ? PUTIH : HITAM, stroke: HITAM, tebal: 1.75, r: 16, nama: "Tugas ke-" + (i + 1) })
    if (i) teks(n, String(i + 1), 0, 6, { s: 13, lh: 20, b: true, w: 32, rata: "CENTER" })
    else ikon(n, "centang", 7, 7, 18, PUTIH, 3)
  }
  teks(jalur, "1 dari 3 tugas", 22, 66, { s: 12, c: ABU })
  const hadiah = kotak(jalur, 228, 14, 44, 44, { fill: PUTIH, stroke: HITAM, tebal: 1.75, r: 22, nama: "Hadiah" })
  ikon(hadiah, "api", 11, 11, 22)
  teks(jalur, "+30 XP", 210, 65, { s: 13, b: true, w: 80, rata: "CENTER" })

  // 05-1 Rencanakan Hari Ini: bereskan kemarin
  const f51 = layar("05-1 Rencanakan Hari Ini: bereskan kemarin")
  let y = kepalaPanduan(f51, "Rencanakan Hari Ini", 1, 3, "Bereskan sisa kemarin", "Tentukan dulu yang belum selesai, supaya tidak tercecer.", "04-1")
  y = judulBagian(f51, y, "Tugas belum selesai", "2")
  function sisa(y: number, nama: string, ket: string, pilih: number) {
    const k = kotak(f51, TEPI_X, y + 4, ISI, 98, { stroke: TEPI, r: 12, nama: "Sisa: " + nama })
    teks(k, nama, 12, 10, { s: 14, m: true })
    teks(k, ket, 12, 30, { s: 12, c: ABU })
    barisPil(k, ["Hari ini", "Pindah hari", "Hapus"], 12, 54, pilih)
    return y + 110
  }
  y = sisa(y, "Balas email dosen", "Kuliah · tenggat kemarin", 0)
  y = sisa(y, "Cuci motor", "Diri · tanpa tenggat", 1)
  y = judulBagian(f51, y + 12, "Ikrar belum diisi", "1")
  y = habit(f51, y, "Ibadah pagi", "Kemarin dijalankan?", [["tambah", false], ["kurang", false]])
  teks(f51, "Lewat dari kemarin tidak bisa diisi lagi.", TEPI_X, y + 8, { s: 12, c: ABU })
  tombol(f51, "Lanjut", TEPI_X, 736, ISI, true, "05-2")

  // 05-2 Rencanakan Hari Ini: pilih tugas
  const f52 = layar("05-2 Rencanakan Hari Ini: pilih tugas")
  y = kepalaPanduan(f52, "Rencanakan Hari Ini", 2, 3, "Apa yang dikerjakan hari ini?", "Pilih secukupnya. Sisanya tetap aman di rencana minggu.", "04-1")
  function pilihTugas(y: number, nama: string, ket: string, pilih: boolean) {
    const r = baris(f52, y, 49, "Pilih: " + nama)
    kotakCentang(r, 0, 13, pilih)
    teks(r, nama, 34, 5, { s: 14, m: true })
    teks(r, ket, 34, 25, { s: 12, c: ABU })
    return y + 49
  }
  y = judulBagian(f52, y, "Dari rencana minggu ini", "4 dari 5")
  y = pilihTugas(y, "Tulis latar belakang", "Skripsi · sulit, 50 XP", true)
  y = pilihTugas(y, "Kirim laporan mingguan", "Kerja · sedang, 25 XP", true)
  y = pilihTugas(y, "Bayar tagihan internet", "Diri · mudah, 10 XP", true)
  y = pilihTugas(y, "Beli token listrik", "Diri · mudah, 10 XP", true)
  y = pilihTugas(y, "Revisi bab 1", "Skripsi · sedang, 25 XP", false)
  y = judulBagian(f52, y + 14, "Tenggat dekat", "1 dari 2")
  y = pilihTugas(y, "Pesan tiket kereta", "Diri · tenggat besok", true)
  y = pilihTugas(y, "Kumpul bab 1", "Skripsi · tenggat Jum", false)
  const baru = ke(kotak(f52, TEPI_X, y + 12, ISI, 44, { stroke: ABU, tebal: 1.5, putus: true, r: 12, nama: "Tambah tugas baru" }), "21")
  ikon(baru, "tambah", 92, 13, 18)
  teks(baru, "Tambah tugas baru", 116, 12, { s: 14, lh: 20, m: true })
  teks(f52, "6 tugas untuk hari ini, termasuk 1 dari kemarin", TEPI_X, 706, { s: 12, c: ABU, w: ISI, rata: "CENTER" })
  tombol(f52, "Kembali", TEPI_X, 736, 104, false, "05-1")
  tombol(f52, "Lanjut", 130, 736, 214, true, "05-3")

  // 05-3 Rencanakan Hari Ini: pilih fokus
  const f53 = layar("05-3 Rencanakan Hari Ini: pilih fokus")
  y = kepalaPanduan(f53, "Rencanakan Hari Ini", 3, 3, "Mana 3 yang paling penting?", "Fokus tampil paling atas di Hari Ini.", "04-1")
  y = judulBagian(f53, y, "Tugas hari ini", "3 dari 3 dipilih")
  const calon: [string, string, number][] = [
    ["Tulis latar belakang", "Skripsi · sulit, 50 XP", 1],
    ["Kirim laporan mingguan", "Kerja · sedang, 25 XP", 2],
    ["Bayar tagihan internet", "Diri · mudah, 10 XP", 3],
    ["Balas email dosen", "Kuliah · tenggat kemarin", 0],
    ["Pesan tiket kereta", "Diri · tenggat besok", 0],
    ["Beli token listrik", "Diri · mudah, 10 XP", 0],
  ]
  for (const [nama, ket, no] of calon) {
    const r = kotak(f53, TEPI_X, y + 4, ISI, 52, { fill: no ? MUDA : PUTIH, stroke: no ? HITAM : GARIS, tebal: no ? 1.5 : 1, r: 12, nama: "Calon fokus: " + nama })
    teks(r, nama, 12, 7, { s: 14, m: true })
    teks(r, ket, 12, 27, { s: 12, c: ABU })
    const n = kotak(r, 290, 13, 26, 26, { fill: no ? HITAM : PUTIH, stroke: no ? HITAM : TEPI, tebal: 1.5, r: 13, nama: "Nomor fokus" })
    if (no) teks(n, String(no), 0, 4, { s: 13, lh: 18, b: true, c: PUTIH, w: 26, rata: "CENTER" })
    y += 58
  }
  y = judulBagian(f53, y + 18, "Jangan lupa habit hari ini", "3")
  barisPil(f53, ["Membaca", "Minum obat", "Ibadah pagi"], TEPI_X, y + 4)
  tombol(f53, "Kembali", TEPI_X, 736, 104, false, "05-2")
  tombol(f53, "Mulai hari ini", 130, 736, 214, true, "04-1")

  // Lembar bawah: Hari Ini terlihat redup di belakangnya
  function lembar(f: FrameNode, atas: number) {
    isiHariIni(f)
    // Tombol di latar tidak boleh bisa diketuk
    for (const n of f.findAll(x => x.getPluginData(KUNCI) !== "")) n.setPluginData(KUNCI, "")
    ke(kotak(f, 0, 0, LEBAR, TINGGI, { fill: "#000000", opacity: 0.45, nama: "Latar redup (ketuk untuk tutup)" }), "<")
    const l = kotak(f, 0, atas, LEBAR, TINGGI - atas + 24, { fill: PUTIH, r: 20, nama: "Lembar bawah" })
    kotak(l, 162, 8, 36, 4, { fill: SEDANG, r: 2, nama: "Pegangan" })
    return l
  }

  // 21 Tambah Cepat
  const f21 = layar("21 Tambah Cepat")
  const l21 = lembar(f21, 234)
  const input = kotak(l21, TEPI_X, 24, 272, 48, { stroke: HITAM, tebal: 1.75, r: 12, nama: "Isian judul tugas" })
  const ketik = teks(input, "Pesan tiket kereta", 14, 14, { s: 14, lh: 20, m: true })
  kotak(input, 16 + Math.ceil(ketik.width), 14, 1.5, 20, { fill: HITAM, nama: "Kursor" })
  const kirim = kotak(l21, 296, 24, 48, 48, { fill: HITAM, r: 12, nama: "Tombol simpan" })
  ikon(kirim, "kirim", 13, 13, 22, PUTIH, 2)
  const pilihan: [string, string[], number][] = [
    ["Hari", ["Hari ini", "Besok", "Pilih tanggal"], 0],
    ["Tenggat", ["Tanpa tenggat", "Pilih tanggal"], 0],
    ["Kategori", ["Kuliah", "Kerja", "Diri", "Hobi"], 2],
    ["Kesulitan", ["Mudah", "Sedang", "Sulit"], 0],
    ["Questline", ["Tanpa questline", "Pilih"], 0],
  ]
  pilihan.forEach(([label, isi, aktif], i) => {
    teks(l21, label, TEPI_X, 91 + i * 42, { s: 12, c: ABU })
    barisPil(l21, isi, 88, 84 + i * 42, aktif)
  })
  teks(l21, "Hanya judul yang wajib. Kotak tetap terbuka setelah simpan.", TEPI_X, 296, { s: 11, c: ABU })
  const kb = kotak(f21, 0, 562, LEBAR, 238, { fill: SEDANG, nama: "Keyboard HP" })
  for (const [i, n] of [10, 9, 7].entries()) {
    const mulai = (LEBAR - (n * 34 - 5)) / 2
    for (let k = 0; k < n; k++) kotak(kb, mulai + k * 34, 14 + i * 50, 29, 40, { fill: PUTIH, r: 5, nama: "Tombol huruf" })
  }
  kotak(kb, 90, 164, 180, 40, { fill: PUTIH, r: 5, nama: "Spasi" })

  // 22 Detail Tugas
  const f22 = layar("22 Detail Tugas")
  const l22 = lembar(f22, 44)
  ikon(l22, "hapus", 284, 22, 22)
  ke(ikon(l22, "tutup", 322, 22, 22), "<")
  teks(l22, "Detail tugas", TEPI_X, 24, { s: 12, c: ABU })
  kotakCentang(l22, TEPI_X, 58, false, 24)
  teks(l22, "Tulis latar belakang", 52, 56, { s: 20, b: true })
  y = judulBagian(l22, 98, "Sub-tugas", "2 dari 5")
  const batang = kotak(l22, TEPI_X, y, ISI, 6, { fill: SEDANG, r: 3, nama: "Batang sub-tugas" })
  kotak(batang, 0, 0, ISI * 0.4, 6, { fill: HITAM, r: 3, nama: "Terisi" })
  y += 12
  const sub: [string, boolean][] = [["Cari 5 jurnal", true], ["Catat poin penting", true], ["Tulis paragraf masalah", false], ["Tulis paragraf tujuan", false], ["Rapikan sitasi", false]]
  for (const [nama, selesai] of sub) {
    const r = kotak(l22, TEPI_X, y, ISI, 34, { nama: "Sub-tugas: " + nama })
    kotakCentang(r, 0, 8, selesai, 18)
    teks(r, nama, 30, 7, { s: 14, c: selesai ? ABU : HITAM, coret: selesai })
    ikon(r, "geser", 308, 7, 20, ABU)
    y += 34
  }
  ikon(l22, "tambah", TEPI_X, y + 8, 18, ABU)
  teks(l22, "Tambah sub-tugas", 46, y + 7, { s: 14, c: ABU })
  y += 42
  const rincian: [string, string, string][] = [
    ["Hari dikerjakan", "Rab, 23 Des", ""], ["Tenggat", "Jum, 25 Des", ""], ["Prioritas", "Tinggi", ""],
    ["Kesulitan", "Sulit · 50 XP", ""], ["Kategori", "Kuliah", "19"], ["Questline", "Skripsi · Bab 1", "13"], ["Catatan", "Pakai format kampus", ""],
  ]
  kotak(l22, TEPI_X, y, ISI, 1, { fill: GARIS, nama: "Garis" })
  for (const [label, nilai, tujuan] of rincian) {
    const r = baris(l22, y, 40, "Rincian: " + label)
    teks(r, label, 0, 10, { s: 14, c: ABU })
    teks(r, nilai, 110, 10, { s: 14, m: true, w: 200, rata: "RIGHT" })
    ikon(r, "lanjut", 314, 12, 16, ABU)
    if (tujuan) ke(r, tujuan)
    y += 40
  }
  tombol(f22, "Tandai selesai · +50 XP", TEPI_X, 736, ISI, true, "04-1")

  // ---------- 5. Timpa section lama, kalau ada ----------
  // Bingkai layar lama dipertahankan (letak dan tautannya tetap), hanya isinya yang diganti.
  const nomor = (n: SceneNode) => n.name.split(" ")[0]
  const layarLama = (s: SectionNode, no: string) => s.children.find(c => c.type === "FRAME" && nomor(c) === no && c.findAll(x => x.getPluginData(KUNCI) !== "").length > 0) as FrameNode | undefined
  const adaLayar = (s: SectionNode) => daftarLayar.some(f => !!layarLama(s, nomor(f)))
  const dipilih = figma.currentPage.selection.filter(n => n.type === "SECTION" && n !== section) as SectionNode[]
  // Nama lama tetap dikenali, supaya penggantian nama tidak membuat section ganda
  const dikenal = (nama: string) => nama === NAMA_SECTION || NAMA_LAMA.indexOf(nama) >= 0
  const senama = hal.children.filter(n => n.type === "SECTION" && n !== section && dikenal(n.name)) as SectionNode[]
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
    if (dikenal(lama.name)) lama.name = NAMA_SECTION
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

  const perluLebar = Math.max(...daftarLayar.map(f => f.x + f.width + 80)), perluTinggi = Math.max(TINGGI + 180, ...daftarLayar.map(f => f.y + TINGGI + 80))
  if (!lama) section.resizeWithoutConstraints(perluLebar, perluTinggi)
  else section.resizeWithoutConstraints(Math.max(section.width, ...daftarLayar.map(f => f.x + f.width + 80)), Math.max(section.height, ...daftarLayar.map(f => f.y + TINGGI + 80)))
  const hasil = await sambungkan()
  try {
    const awal = daftarLayar.find(f => f.name.startsWith(LAYAR_AWAL))
    const titik: any[] = (hal as any).flowStartingPoints
    const rapi = titik.map(t => ({ nodeId: t.nodeId, name: dikenal(t.name) ? NAMA_SECTION : t.name }))
    if (awal && !rapi.some(t => t.nodeId === awal.id)) rapi.push({ nodeId: awal.id, name: NAMA_SECTION })
    if (awal) (hal as any).flowStartingPoints = rapi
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
