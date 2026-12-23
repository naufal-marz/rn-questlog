// Wireframe section B dan D sekaligus (9 + 11 gambar)
// Cara pakai: di Scripter tekan + (script baru), tempel seluruh isi file ini, lalu tekan Run.
// Isinya sama dengan section-b-hari-ini.ts dan section-d-questline.ts, dijalankan berurutan.

(async () => {
await (async () => {
let bersihkan = () => {}; try {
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
}
})()

await (async () => {
let bersihkan = () => {}; try {
  const NAMA_SECTION = "D. Questline"
  const NAMA_LAMA: string[] = ["D. Project"] // nama section di versi sebelumnya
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
    buku: '<path d="M12 7c-2-1.5-5-2-8-2v13c3 0 6 .5 8 2 2-1.5 5-2 8-2V5c-3 0-6 .5-8 2zM12 7v13"/>',
    barbel: '<path d="M7 7v10M17 7v10M4 9.5v5M20 9.5v5M7 12h10"/>',
    pil: '<rect x="3" y="8" width="18" height="8" rx="4"/><path d="M12 8v8"/>',
    bulan: '<path d="M19 14.5A8 8 0 0 1 9.5 5 8 8 0 1 0 19 14.5z"/>',
    mata: '<path d="M2.5 12C5 7.5 8.5 5.5 12 5.5s7 2 9.5 6.5c-2.5 4.5-6 6.5-9.5 6.5S5 16.5 2.5 12z"/><circle cx="12" cy="12" r="3"/>',
    surat: '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M4 7l8 6 8-6"/>',
    gembok: '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
    info: '<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8v.1"/>',
    pedang: '<path d="M20 4l-1 5-9 9-4-4 9-9zM5 13l6 6M8 16l-4 4"/>',
    daun: '<path d="M6 18C4 10 9 5 20 4c0 11-5 16-14 14zM4 21c1-5 4-8 9-11"/>',
    hati: '<path d="M12 20C6 16 3.5 12.5 3.5 9A4.500 4.500 0 0 1 12 7a4.500 4.500 0 0 1 8.500 2c0 3.500-2.500 7-8.500 11z"/>',
    putus: '<path d="M7 18h10a4 4 0 0 0 .8-7.900A6 6 0 0 0 8.200 7.400M6.500 9.500A4.300 4.300 0 0 0 7 18M4 4l16 16"/>',
    jalan: '<circle cx="13" cy="4.500" r="1.800"/><path d="M13 8l-2 6 3 3v4M11 14l-3 7M13 9l3 3h2M12 9l-4 2v3"/>',
    meja: '<path d="M3 9h18M5 9v10M19 9v10M13 9v5h6"/>',
    ide: '<path d="M9 18h6M10 21h4M8.500 14.500a6 6 0 1 1 7 0c-.5.5-.5 1.500-.5 3.500H9c0-2 0-3-.5-3.500z"/>',
    baju: '<path d="M8 4L3 7l2 4 2-1v10h10V10l2 1 2-4-5-3c-1 2-7 2-8 0z"/>',
    tahap: '<circle cx="5" cy="12" r="2.500"/><circle cx="19" cy="12" r="2.500"/><path d="M7.500 12h9"/>',
    map: '<path d="M3 7a2 2 0 0 1 2-2h4l2 2.500h8a2 2 0 0 1 2 2V17a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>',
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

  function tombolTambah(f: FrameNode, nama = "Tombol tambah cepat", tujuan = "21") {
    const b = kotak(f, 290, 668, 54, 54, { fill: HITAM, r: 16, nama })
    ikon(b, "tambah", 14, 14, 26, PUTIH, 2)
    ke(b, tujuan)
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

  // 11 Questline
  function kepalaQuestline(f: FrameNode) {
    teks(f, "Weekly", TEPI_X, 38, { s: 24, b: true })
    const buat = ke(pil(f, "Buat Questline", 0, 40), "12-1")
    buat.x = LEBAR - TEPI_X - buat.width
    const seg = kotak(f, TEPI_X, 82, ISI, 38, { fill: MUDA, r: 10, nama: "Pilihan Minggu | Questline" })
    const segA = ke(kotak(seg, 3, 3, 160, 32, { r: 8, nama: "Minggu" }), "08")
    teks(segA, "Minggu", 0, 7, { s: 13, lh: 18, m: true, c: ABU, w: 160, rata: "CENTER" })
    const segB = kotak(seg, 165, 3, 160, 32, { fill: HITAM, r: 8, nama: "Questline (aktif)" })
    teks(segB, "Questline", 0, 7, { s: 13, lh: 18, b: true, c: PUTIH, w: 160, rata: "CENTER" })
  }
  const f11 = layar("11 Questline")
  kepalaQuestline(f11)
  y = judulBagian(f11, 134, "Sedang berjalan", "3")
  // Bentuk Bertahap menonjolkan langkah berikutnya, bentuk Daftar menonjolkan tenggat terdekat
  const daftar: [string, string, "Bertahap" | "Daftar", number, number, string, string][] = [
    ["Laporan akhir tahun", "Kerja · tenggat Kam, 31 Des", "Bertahap", 1, 4, "Kumpulkan data penjualan", "13"],
    ["UAS Semester 5", "Kuliah · tenggat Jum, 8 Jan", "Daftar", 6, 9, "Presentasi database, 28 Des", "13-2"],
    ["Skripsi", "Kuliah · tenggat 30 Jun 2027", "Bertahap", 3, 11, "Tulis latar belakang", "13"],
  ]
  for (const [nama, ket, bentuk, beres, semua, lanjut, tujuan] of daftar) {
    const k = ke(kotak(f11, TEPI_X, y + 4, ISI, 132, { stroke: TEPI, r: 12, nama: "Questline: " + nama }), tujuan)
    teks(k, nama, 14, 12, { s: 15, lh: 20, b: true })
    teks(k, ket, 14, 34, { s: 12, c: ABU })
    const l = kotak(k, 200, 13, 40, 22, { stroke: ABU, r: 11, nama: "Bentuk: " + bentuk })
    ikon(l, bentuk === "Daftar" ? "rencana" : "tahap", 7, 4, 14, HITAM, 2)
    const lt = teks(l, bentuk, 25, 3, { s: 11, lh: 16, m: true })
    l.resize(Math.ceil(lt.width) + 34, 22)
    l.x = ISI - 14 - l.width
    batang(k, 14, 62, 300, beres / semua)
    teks(k, `${beres} dari ${semua} tugas`, 14, 74, { s: 12, c: ABU })
    teks(k, Math.round(beres / semua * 100) + "%", 214, 74, { s: 12, m: true, w: 100, rata: "RIGHT" })
    const n = kotak(k, 8, 96, 312, 28, { fill: MUDA, r: 8, nama: bentuk === "Daftar" ? "Tenggat terdekat" : "Langkah berikutnya" })
    const awalan = teks(n, bentuk === "Daftar" ? "Tenggat dekat:" : "Berikutnya:", 8, 5, { s: 12, lh: 18, c: ABU })
    teks(n, lanjut, 14 + Math.ceil(awalan.width), 5, { s: 12, lh: 18, m: true })
    y += 144
  }
  const lipat = kotak(f11, TEPI_X, y + 12, 200, 24, { nama: "Questline selesai (terlipat)" })
  ikon(lipat, "lanjut", -2, 3, 16)
  teks(lipat, "Selesai (1)", 18, 2, { s: 14, b: true })
  tombolTambah(f11)
  menuBawah(f11, 1)

  // 11-2 Petunjuk pertama kali: muncul saat subtab Questline pertama kali dibuka, jadi latarnya masih kosong
  const f112 = layar("11-2 Petunjuk: Questline")
  kepalaQuestline(f112)
  const kosong = kotak(f112, TEPI_X, 136, ISI, 150, { stroke: TEPI, tebal: 1.5, putus: true, r: 14, nama: "Belum ada questline" })
  teks(kosong, "Belum ada questline", 0, 54, { s: 14, lh: 20, b: true, w: ISI, rata: "CENTER" })
  teks(kosong, "Punya pekerjaan besar? Pecah di sini.", 0, 76, { s: 12, c: ABU, w: ISI, rata: "CENTER" })
  tombolTambah(f112)
  menuBawah(f112, 1)
  redupkan(f112, "11")
  // Subtab Questline tetap terang, dengan tepi putih di sekelilingnya
  kotak(f112, 173, 77, 176, 48, { fill: PUTIH, r: 14, nama: "Sorotan" })
  const sorot = kotak(f112, 181, 85, 160, 32, { fill: HITAM, r: 8, nama: "Subtab yang disorot" })
  teks(sorot, "Questline", 0, 7, { s: 13, lh: 18, b: true, c: PUTIH, w: 160, rata: "CENTER" })
  const p112 = kotakPetunjuk(f112, 146, 330, 261, "Questline", "Kumpulan tugas untuk satu tujuan. Ada dua bentuk yang bisa kamu pilih:", "11")
  const pilihan: [string, string][] = [["Bertahap", "Untuk tahap berurutan"], ["Daftar", "Untuk kelompok bebas"]]
  pilihan.forEach(([nama, ket], i) => {
    const k = kotak(p112, 16 + i * 152, 114, 144, 138, { fill: MUDA, r: 14, nama: "Bentuk " + nama })
    if (i === 0) {
      kotak(k, 27, 34, 88, 2, { fill: HITAM, nama: "Garis tahap" })
      for (let t = 0; t < 3; t++) {
        const n = kotak(k, 14 + t * 38, 22, 26, 26, { fill: t ? PUTIH : HITAM, stroke: HITAM, tebal: 1.75, r: 13, nama: "Tahap " + (t + 1) })
        teks(n, String(t + 1), 0, 4, { s: 12, lh: 18, b: true, c: t ? HITAM : PUTIH, w: 26, rata: "CENTER" })
      }
    } else for (let t = 0; t < 3; t++) {
      const c = kotak(k, 14, 15 + t * 19, 14, 14, { fill: t < 2 ? HITAM : PUTIH, stroke: HITAM, tebal: 1.5, r: 4, nama: "Centang" })
      if (t < 2) ikon(c, "centang", 2, 2, 10, PUTIH, 3)
      kotak(k, 36, 19 + t * 19, [74, 56, 66][t], 5, { fill: SEDANG, r: 2.5, nama: "Tugas" })
    }
    teks(k, nama, 14, 76, { s: 14, lh: 20, b: true })
    teks(k, ket, 14, 97, { s: 12, lh: 17, c: ABU, w: 120 })
  })

  // 12-1 Buat Questline: tujuan
  const f121 = layar("12-1 Buat Questline: tujuan")
  y = kepalaPanduan(f121, "Buat Questline", 1, 4, "Apa hasil akhirnya?", "Tulis seperti sudah selesai, supaya arahnya jelas.", "11", "Batal")
  y = isian(f121, y + 4, "Nama questline", "Skripsi", false)
  y = isian(f121, y, "Hasil akhir", "Lulus sidang skripsi", true)
  teks(f121, "Kategori", TEPI_X, y, { s: 12, c: ABU })
  barisPil(f121, ["Kuliah", "Kerja", "Diri", "Hobi"], TEPI_X, y + 22, 0, 36)
  // Pilihan bentuk: dua kartu dengan gambar kecil. Di prototype, kartu Daftar langsung menuju 12-3b.
  y = judulBagian(f121, y + 76, "Bentuk", "Pilih satu") + 4
  const bentuk: [string, string, string][] = [["Bertahap", "Berurutan, seperti bab demi bab skripsi.", ""], ["Daftar", "Tanpa urutan, seperti tugas per mata kuliah.", "12-3b"]]
  bentuk.forEach(([nama, ket, tujuan], i) => {
    const aktif = i === 0
    const k = kotak(f121, TEPI_X + i * 168, y, 160, 152, { fill: aktif ? MUDA : PUTIH, stroke: aktif ? HITAM : TEPI, tebal: aktif ? 2 : 1.5, r: 16, nama: "Bentuk " + nama })
    if (tujuan) ke(k, tujuan)
    if (aktif) {
      kotak(k, 25, 32, 88, 2, { fill: HITAM, nama: "Garis tahap" })
      for (let t = 0; t < 3; t++) {
        const n = kotak(k, 14 + t * 38, 20, 26, 26, { fill: t === 0 ? HITAM : PUTIH, stroke: HITAM, tebal: 1.75, r: 13, nama: "Tahap " + (t + 1) })
        teks(n, String(t + 1), 0, 4, { s: 12, lh: 18, b: true, c: t === 0 ? PUTIH : HITAM, w: 26, rata: "CENTER" })
      }
      const c = kotak(k, 130, 12, 20, 20, { fill: HITAM, r: 10, nama: "Dipilih" })
      ikon(c, "centang", 3, 3, 14, PUTIH, 3)
    } else for (let t = 0; t < 3; t++) {
      const c = kotak(k, 14, 13 + t * 19, 14, 14, { fill: t < 2 ? HITAM : PUTIH, stroke: HITAM, tebal: 1.5, r: 4, nama: "Centang" })
      if (t < 2) ikon(c, "centang", 2, 2, 10, PUTIH, 3)
      kotak(k, 36, 17 + t * 19, [74, 56, 66][t], 5, { fill: SEDANG, r: 2.5, nama: "Tugas" })
    }
    teks(k, nama, 14, 78, { s: 15, lh: 20, b: true })
    teks(k, ket, 14, 102, { s: 12, c: ABU, w: 134 })
  })
  y += 168
  const saran = kotak(f121, TEPI_X, y, ISI, 40, { fill: MUDA, r: 12, nama: "Contoh hasil akhir" })
  ikon(saran, "ide", 12, 10, 20)
  teks(saran, "Contoh hasil akhir: semua UAS terkumpul", 42, 11, { s: 12, lh: 18, c: ABU })
  tombol(f121, "Lanjut", TEPI_X, 736, ISI, true, "12-2")

  // 12-2 Buat Questline: tenggat
  const f122 = layar("12-2 Buat Questline: tenggat")
  y = kepalaPanduan(f122, "Buat Questline", 2, 4, "Kapan harus selesai?", "Boleh dikosongkan kalau belum tahu.", "11", "Batal")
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

  // 12-3 Buat Questline: milestone
  const f123 = layar("12-3 Buat Questline: milestone")
  y = kepalaPanduan(f123, "Buat Questline", 3, 4, "Apa saja bagian besarnya?", "Tulis 2 sampai 5 milestone, urut dari yang pertama.", "11", "Batal")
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

  // 12-4 Buat Questline: tugas kecil
  const f124 = layar("12-4 Buat Questline: tugas kecil")
  y = kepalaPanduan(f124, "Buat Questline", 4, 4, "Apa langkah pertamanya?", "Tulis tugas kecil yang bisa selesai dalam 1 hari.", "11", "Batal")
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
  duaTombol(f124, "Kembali", "12-3", "Buat questline", "13")

  // 12-3b Buat Questline, bentuk Daftar: kelompok
  const f123b = layar("12-3b Buat Questline: kelompok (bentuk Daftar)")
  y = kepalaPanduan(f123b, "Buat Questline", 3, 4, "Mau dikelompokkan apa?", "Urutannya bebas, jadi boleh dikerjakan dari mana saja.", "11", "Batal")
  y = judulBagian(f123b, y, "Kelompok", "3 kelompok")
  for (const nama of ["Basis Data", "Pemrograman Mobile", "Statistika"]) {
    const k = kotak(f123b, TEPI_X, y + 4, ISI, 52, { stroke: TEPI, r: 12, nama: "Kelompok: " + nama })
    const n = kotak(k, 10, 10, 32, 32, { fill: MUDA, r: 10, nama: "Tempat ikon" })
    ikon(n, "map", 7, 7, 18)
    teks(k, nama, 54, 16, { s: 14, lh: 20, m: true })
    ikon(k, "tutup", 258, 17, 18, ABU)
    ikon(k, "geser", 294, 16, 20, ABU)
    y += 60
  }
  y = tambahPutus(f123b, y + 4, "Tulis kelompok lain", 48)
  const tipsB = kotak(f123b, TEPI_X, y + 20, ISI, 78, { fill: MUDA, r: 12, nama: "Contoh kelompok" })
  teks(tipsB, "Contoh kelompok", 14, 12, { s: 13, lh: 18, b: true })
  teks(tipsB, "Mata kuliah saat musim UAS, atau nama ruangan saat bersih-bersih rumah.", 14, 32, { s: 12, c: ABU, w: 300 })
  duaTombol(f123b, "Kembali", "12-1", "Lanjut", "12-4b")

  // 12-4b Buat Questline, bentuk Daftar: tugas dan tenggat
  const f124b = layar("12-4b Buat Questline: tugas dan tenggat (bentuk Daftar)")
  y = kepalaPanduan(f124b, "Buat Questline", 4, 4, "Apa saja tugasnya?", "Tulis tugas dan tenggatnya, satu kelompok demi satu.", "11", "Batal")
  y = judulBagian(f124b, y, "Basis Data", "4 tugas") + 4
  for (const [nama, tenggat] of [["Rancang ERD", "Sen, 14 Des"], ["Normalisasi tabel", "Jum, 18 Des"], ["Laporan praktikum", "Sel, 22 Des"], ["Presentasi database", ""]]) {
    const k = kotak(f124b, TEPI_X, y, ISI, 48, { stroke: tenggat ? TEPI : HITAM, tebal: tenggat ? 1 : 1.75, r: 12, nama: "Tugas: " + nama })
    teks(k, nama, 12, 14, { s: 14, lh: 20, m: true })
    const p = kotak(k, 0, 9, 40, 30, { fill: tenggat ? MUDA : PUTIH, stroke: tenggat ? undefined : ABU, putus: !tenggat, r: 8, nama: tenggat ? "Tenggat " + tenggat : "Pilih tenggat" })
    ikon(p, "kalender", 8, 7, 16, tenggat ? HITAM : ABU)
    const pt = teks(p, tenggat || "Tenggat", 29, 6, { s: 12, lh: 18, m: true, c: tenggat ? HITAM : ABU })
    p.resize(Math.ceil(pt.width) + 38, 30)
    p.x = 292 - p.width
    ikon(k, "tutup", 300, 15, 18, ABU)
    y += 54
  }
  y = tambahPutus(f124b, y + 2, "Tulis tugas berikutnya", 48)
  y = judulBagian(f124b, y + 20, "Kelompok lain", "Boleh diisi nanti")
  for (const [nama, ket] of [["Pemrograman Mobile", "3 tugas"], ["Statistika", "2 tugas"]]) {
    const r = baris(f124b, y, 44, "Kelompok: " + nama)
    ikon(r, "map", 0, 12, 18, ABU)
    teks(r, nama, 28, 12, { s: 14, lh: 20 })
    teks(r, ket, 190, 13, { s: 12, c: ABU, w: 110, rata: "RIGHT" })
    ikon(r, "lanjut", 310, 13, 18, ABU)
    y += 44
  }
  duaTombol(f124b, "Kembali", "12-3b", "Buat questline", "13-2")

  // 13 Detail Questline
  const f13 = layar("13 Detail Questline")
  ke(ikon(f13, "kembali", TEPI_X - 4, 34, 24), "11")
  teks(f13, "Detail Questline", 80, 36, { s: 15, b: true, w: 200, rata: "CENTER" })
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

  // 13-2 Detail Questline, bentuk Daftar. Semua tugas terlihat dalam satu layar supaya enak di-screenshot.
  const KELOMPOK: [string, [string, string, boolean][]][] = [
    ["Basis Data", [["Rancang ERD", "Sen, 14 Des", true], ["Normalisasi tabel", "Jum, 18 Des", true], ["Laporan praktikum", "Sel, 22 Des", true], ["Presentasi database", "Sen, 28 Des", false]]],
    ["Pemrograman Mobile", [["Rancang wireframe", "Rab, 16 Des", true], ["Buat prototype", "Sen, 21 Des", true], ["Demo aplikasi", "Rab, 6 Jan", false]]],
    ["Statistika", [["Latihan soal bab 5", "Kam, 17 Des", true], ["Rangkuman materi", "Jum, 8 Jan", false]]],
  ]
  function isiDaftar(f: FrameNode) {
    ke(ikon(f, "kembali", TEPI_X - 4, 34, 24), "11")
    teks(f, "Detail Questline", 80, 36, { s: 15, b: true, w: 200, rata: "CENTER" })
    ikon(f, "titik", 322, 35, 22, HITAM, 2.5)
    const kp = kotak(f, TEPI_X, 72, ISI, 104, { fill: HITAM, r: 16, nama: "Kartu kemajuan" })
    teks(kp, "UAS Semester 5", 16, 14, { s: 18, lh: 24, b: true, c: PUTIH })
    teks(kp, "Kuliah · tenggat Jum, 8 Jan 2027", 16, 40, { s: 12, c: SEDANG })
    teks(kp, "6", 208, 14, { s: 36, lh: 42, b: true, c: PUTIH, w: 56, rata: "RIGHT" })
    teks(kp, "dari 9", 262, 31, { s: 14, lh: 20, c: SEDANG, w: 50, rata: "RIGHT" })
    const b = kotak(kp, 16, 78, 296, 8, { fill: ABU, r: 4, nama: "Batang kemajuan" })
    kotak(b, 0, 0, 296 * 6 / 9, 8, { fill: PUTIH, r: 4, nama: "Kemajuan" })
    let y = 188
    for (const [nama, isi] of KELOMPOK) {
      const beres = isi.filter(t => t[2]).length
      const k = kotak(f, TEPI_X, y, ISI, 50 + isi.length * 32, { stroke: TEPI, tebal: 1.5, r: 14, nama: "Kelompok: " + nama })
      teks(k, nama, 14, 12, { s: 15, lh: 20, b: true })
      teks(k, `${beres} dari ${isi.length}`, 170, 13, { s: 12, lh: 18, m: true, c: ABU, w: 80, rata: "RIGHT" })
      ke(ikon(k, "tambah", 262, 13, 18), "21")
      const menu = ikon(k, "titik", 295, 12, 20, HITAM, 2.5)
      if (nama === "Basis Data") ke(menu, "13-3")
      isi.forEach(([tugas, tenggat, selesai], i) => {
        const r = ke(kotak(k, 14, 42 + i * 32, 300, 32, { nama: "Tugas: " + tugas }), "22")
        kotakCentang(r, 0, 6, selesai, 20)
        teks(r, tugas, 30, 6, { s: 14, lh: 20, m: !selesai, c: selesai ? ABU : HITAM, coret: selesai })
        teks(r, tenggat, 200, 7, { s: 12, lh: 18, m: !selesai, c: selesai ? ABU : HITAM, w: 100, rata: "RIGHT", coret: selesai })
      })
      y += 60 + isi.length * 32
    }
    tambahPutus(f, y + 2, "Tambah kelompok", 44)
  }
  const f132 = layar("13-2 Detail Questline: bentuk Daftar")
  isiDaftar(f132)

  // 13-3 Popup hapus kelompok
  const f133 = layar("13-3 Popup hapus kelompok")
  isiDaftar(f133)
  for (const n of f133.findAll(x => x.getPluginData(KUNCI) !== "")) n.setPluginData(KUNCI, "") // latar tidak bisa diketuk
  ke(kotak(f133, 0, 0, LEBAR, TINGGI, { fill: "#000000", opacity: 0.55, nama: "Latar redup (ketuk untuk batal)" }), "13-2")
  const pop = kotak(f133, 28, 226, 304, 322, { fill: PUTIH, r: 24, nama: "Popup hapus" })
  const lk = kotak(pop, 124, 24, 56, 56, { fill: MUDA, r: 28, nama: "Tempat ikon" })
  ikon(lk, "hapus", 15, 15, 26)
  teks(pop, "Hapus Basis Data\nbeserta 4 tugas di dalamnya?", 20, 94, { s: 17, lh: 24, b: true, w: 264, rata: "CENTER" })
  teks(pop, "XP yang sudah kamu dapat tetap ada, dan level tidak turun.", 24, 150, { s: 13, lh: 19, c: ABU, w: 256, rata: "CENTER" })
  tombol(pop, "Batal", 20, 204, 264, true, "13-2")
  tombol(pop, "Hapus 4 tugas", 20, 258, 264, false, "13-2")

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
    // Kotak judul ikut diganti kalau tulisannya masih nama lama
    const judulLama = lama.children.find(c => c.type === "FRAME" && c.name === "Judul section") as FrameNode | undefined
    if (judulLama) {
      const tulisanLama = judulLama.children.find(c => c.type === "TEXT") as TextNode | undefined
      if (tulisanLama && NAMA_LAMA.indexOf(tulisanLama.characters) >= 0) {
        for (const n of judulLama.children.slice()) n.remove()
        judulLama.resize(judul.width, judul.height)
        for (const n of judul.children.slice()) {
          const x = n.x, y = n.y
          judulLama.appendChild(n)
          n.x = x
          n.y = y
        }
      }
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

  const perluLebar = Math.max(...daftarLayar.map(f => f.x + f.width + 80)), perluTinggi = Math.max(TINGGI + 310, ...daftarLayar.map(f => f.y + TINGGI + 80))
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
}
})()
})()
