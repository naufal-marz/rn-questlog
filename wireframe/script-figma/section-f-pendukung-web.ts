// Wireframe section F. Pendukung dan web (16 gambar)
// Cara pakai: di Scripter tekan + (script baru), tempel seluruh isi file ini, lalu tekan Run.
// Kalau section ini sudah ada di halaman yang dibuka, isi setiap layarnya ditimpa di tempat yang sama.
// Perubahan yang kamu buat sendiri DI DALAM layar ikut tertimpa. Yang ada di luar layar tidak disentuh.

(async () => { let bersihkan = () => {}; try {
  const NAMA_SECTION = "F. Pendukung dan web"
  const NAMA_LAMA: string[] = [] // nama section di versi sebelumnya
  const LAYAR_AWAL = "03"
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
  function tengah(p: Induk, isi: string, y: number, w: number, g: GayaTeks = {}, x = 0) { return teks(p, isi, x, y, { ...g, w, rata: "CENTER" }) }
  function kepala(f: FrameNode, judul: string, tujuan: string, menu = false) {
    ke(ikon(f, "kembali", TEPI_X - 4, 40, 24), tujuan)
    teks(f, judul, 60, 41, { s: 16, lh: 22, b: true, w: 240, rata: "CENTER" })
    if (menu) ikon(f, "titik", 322, 41, 22, HITAM, 2.5)
  }
  function bulat(p: Induk, x: number, y: number, d: number, ik: string, fill: string, c: string, s: number) {
    const k = kotak(p, x, y, d, d, { fill, r: d / 2, nama: "Lingkaran " + ik })
    ikon(k, ik, (d - s) / 2, (d - s) / 2, s, c)
    return k
  }

  // 03 Selamat Datang
  const f3 = layar("03 Selamat Datang")
  kotak(f3, 80, 72, 200, 200, { stroke: TEPI, tebal: 1.5, putus: true, r: 100, nama: "Lingkaran luar" })
  const tokoh3 = kotak(f3, 110, 102, 140, 140, { fill: SEDANG, stroke: HITAM, tebal: 2, r: 70, nama: "Tempat gambar karakter" })
  ikon(tokoh3, "orang", 32, 30, 76, HITAM, 1.25)
  const lv3 = kotak(f3, 116, 226, 128, 34, { fill: HITAM, r: 17, nama: "Level" })
  tengah(lv3, "Level 1 · Novice", 8, 128, { s: 13, lh: 18, b: true, c: PUTIH })
  tengah(f3, "Halo, Arka!", 304, ISI, { s: 26, lh: 34, b: true }, TEPI_X)
  tengah(f3, "Kamu mulai sebagai Novice.\nSelesaikan tugas untuk naik level.", 344, ISI, { s: 15, lh: 23, c: ABU }, TEPI_X)
  teks(f3, "Mau mulai dari mana?", TEPI_X, 422, { s: 14, b: true })
  const mulai: [string, string, string, boolean, string][] = [
    ["rencana", "Rencanakan hari ini", "Tulis tugasmu, lalu pilih fokusnya.", true, "05-2"],
    ["ide", "Ambil dari Papan Quest", "Belum ada ide? Pilih quest ringan.", false, "06"],
  ]
  mulai.forEach(([ik, nama, ket, utama, tujuan], i) => {
    const k = ke(kotak(f3, TEPI_X, 452 + i * 100, ISI, 88, { fill: utama ? HITAM : PUTIH, stroke: HITAM, tebal: 1.75, r: 16, nama: "Pilihan " + nama }), tujuan)
    bulat(k, 16, 20, 48, ik, utama ? PUTIH : MUDA, HITAM, 26)
    teks(k, nama, 80, 21, { s: 16, lh: 22, b: true, c: utama ? PUTIH : HITAM })
    teks(k, ket, 80, 46, { s: 12, c: utama ? SEDANG : ABU })
  })
  const nanti3 = ke(kotak(f3, TEPI_X, 736, ISI, 40, { nama: "Nanti saja" }), "04-2")
  tengah(nanti3, "Nanti saja", 10, ISI, { s: 14, lh: 20, m: true, c: ABU, garis: true })

  // 06 Papan Quest: Paket Harian
  const f6 = layar("06 Papan Quest: Paket Harian")
  kepala(f6, "Papan Quest", "<")
  barisPil(f6, ["Quest Ringan", "Teman Belajar", "Rapikan Rumah"], TEPI_X, 80, 0, 36)
  const papan = kotak(f6, TEPI_X, 130, ISI, 494, { fill: MUDA, stroke: TEPI, tebal: 1.5, r: 18, nama: "Papan" })
  const quest: [string, string, boolean][] = [
    ["meja", "Rapikan meja\n10 menit", true], ["jalan", "Jalan kaki\n15 menit", true],
    ["buku", "Baca\n5 halaman", true], ["surat", "Balas pesan\nyang tertunda", false],
    ["baju", "Siapkan baju\nuntuk besok", false], ["ide", "Catat\nsatu ide", false],
  ]
  quest.forEach(([ik, nama, pilih], i) => {
    const k = kotak(papan, 12 + (i % 2) * 156, 18 + Math.floor(i / 2) * 158, 148, 146, { fill: PUTIH, stroke: pilih ? HITAM : TEPI, tebal: pilih ? 2 : 1, r: 14, nama: "Quest: " + nama.replace("\n", " ") })
    kotak(k, 69, -5, 10, 10, { fill: HITAM, r: 5, nama: "Paku papan" })
    bulat(k, 12, 16, 40, ik, MUDA, HITAM, 24)
    kotakCentang(k, 114, 16, pilih)
    teks(k, nama, 12, 66, { s: 14, lh: 19, b: true })
    teks(k, "+10 XP", 12, 114, { s: 12, m: true, c: ABU })
  })
  teks(f6, "3 quest dipilih", TEPI_X, 640, { s: 14, lh: 20, b: true })
  teks(f6, "Masuk ke tugas hari ini dan dihitung ke Daily Quest.", TEPI_X, 662, { s: 12, c: ABU })
  teks(f6, "+30 XP", 244, 640, { s: 14, lh: 20, b: true, w: 100, rata: "RIGHT" })
  tombol(f6, "Ambil 3 quest", TEPI_X, 736, ISI, true, "04-1")

  // 06-2 Paket Persiapan: tersebar ke beberapa hari
  const f62 = layar("06-2 Paket Persiapan")
  kepala(f62, "Paket Persiapan", "<")
  barisPil(f62, ["Minggu Ujian", "Minggu Deadline", "Akhir Pekan"], TEPI_X, 80, 0, 36)
  const tgl62 = kotak(f62, TEPI_X, 130, ISI, 64, { stroke: HITAM, tebal: 1.75, r: 14, nama: "Tanggal mulai" })
  ikon(tgl62, "kalender", 16, 20, 24)
  teks(tgl62, "Mulai", 54, 11, { s: 12, c: ABU })
  teks(tgl62, "Senin, 28 Desember", 54, 30, { s: 14, lh: 20, b: true })
  teks(tgl62, "Ubah", 252, 23, { s: 13, lh: 18, m: true, w: 60, rata: "RIGHT", garis: true })
  y = judulBagian(f62, 212, "Tersebar ke 5 hari", "5 quest")
  kotak(f62, 39, y + 20, 2, 392, { fill: SEDANG, nama: "Garis waktu" })
  const jadwal: [string, string, string, string][] = [
    ["Sen", "28", "Kumpulkan catatan kuliah", "Mudah · 10 XP"],
    ["Sel", "29", "Buat ringkasan tiap bab", "Sulit · 50 XP"],
    ["Rab", "30", "Kerjakan latihan soal", "Sulit · 50 XP"],
    ["Kam", "31", "Ulangi bagian yang sulit", "Sedang · 25 XP"],
    ["Jum", "1", "Siapkan alat ujian", "Mudah · 10 XP"],
  ]
  for (const [h, t, nama, ket] of jadwal) {
    const b = kotak(f62, TEPI_X, y + 12, 48, 48, { fill: HITAM, stroke: PUTIH, tebal: 3, r: 24, nama: "Hari " + h })
    tengah(b, h, 8, 48, { s: 11, lh: 14, c: SEDANG })
    tengah(b, t, 21, 48, { s: 15, lh: 18, b: true, c: PUTIH })
    const k = kotak(f62, 76, y + 4, 268, 68, { fill: PUTIH, stroke: TEPI, r: 14, nama: "Quest: " + nama })
    kotakCentang(k, 14, 23, true)
    teks(k, nama, 48, 13, { s: 14, lh: 20, b: true })
    teks(k, ket, 48, 36, { s: 12, c: ABU })
    y += 84
  }
  teks(f62, "Quest yang tidak perlu bisa dihapus centangnya.", TEPI_X, y + 12, { s: 12, c: ABU })
  tombol(f62, "Tambahkan 5 quest", TEPI_X, 736, ISI, true, "08-2")

  // 07 Cari dan Filter
  const f7 = layar("07 Cari dan Filter")
  ke(ikon(f7, "kembali", TEPI_X - 4, 48, 24), "<")
  const cari = kotak(f7, 48, 36, 296, 48, { stroke: HITAM, tebal: 1.75, r: 14, nama: "Kotak pencarian" })
  ikon(cari, "cari", 12, 13, 22, ABU)
  const kata = teks(cari, "bab", 44, 13, { s: 15, lh: 22, m: true })
  kotak(cari, 47 + Math.ceil(kata.width), 14, 1.5, 20, { fill: HITAM, nama: "Kursor" })
  ikon(cari, "tutup", 262, 14, 20, ABU)
  barisPil(f7, ["Status", "Kuliah", "Prioritas", "Questline"], TEPI_X, 98, 1, 36)
  function kelompok(judul: string, jumlah: string, isi: [string, string, boolean][]) {
    y = judulBagian(f7, y, judul, jumlah)
    for (const [nama, ket, beres] of isi) {
      const k = ke(kotak(f7, TEPI_X, y + 4, ISI, 66, { fill: beres ? MUDA : PUTIH, stroke: beres ? undefined : TEPI, r: 14, nama: "Hasil: " + nama }), "22")
      kotakCentang(k, 14, 22, beres)
      teks(k, nama, 48, 12, { s: 14, lh: 20, b: !beres, c: beres ? ABU : HITAM, coret: beres })
      teks(k, ket, 48, 35, { s: 12, c: ABU })
      const l = kotak(k, 254, 22, 60, 22, { stroke: ABU, r: 11, nama: "Label questline" })
      tengah(l, "Skripsi", 3, 60, { s: 11, lh: 16 })
      y += 74
    }
    y += 16
  }
  y = 152
  kelompok("Belum selesai", "3", [["Revisi bab 1", "Besok · sedang", false], ["Kumpul bab 1", "Jum, 25 Des · tenggat", false], ["Susun kerangka bab 2", "Sen, 28 Des · sedang", false]])
  kelompok("Selesai", "1", [["Susun kerangka bab 1", "Sab, 19 Des · +25 XP", true]])
  y = judulBagian(f7, y + 4, "Pencarian terakhir", "Hapus")
  barisPil(f7, ["laporan", "tagihan", "slide"], TEPI_X, y + 4, -1, 36)

  // 16 Detail Habit
  const f16 = layar("16 Detail Habit")
  kepala(f16, "Detail Habit", "14", true)
  const kh = kotak(f16, TEPI_X, 78, ISI, 158, { fill: HITAM, r: 18, nama: "Kartu habit" })
  bulat(kh, 16, 16, 48, "matahari", PUTIH, HITAM, 28)
  teks(kh, "Ibadah pagi", 78, 17, { s: 18, lh: 24, b: true, c: PUTIH })
  teks(kh, "Ikrar · setiap hari · Diri", 78, 43, { s: 12, c: SEDANG })
  ikon(kh, "api", 16, 82, 28, PUTIH, 2)
  teks(kh, "8", 50, 77, { s: 28, lh: 36, b: true, c: PUTIH })
  teks(kh, "hari beruntun", 76, 90, { s: 12, c: SEDANG })
  teks(kh, "Rekor 15 hari", 202, 90, { s: 12, m: true, c: PUTIH, w: 110, rata: "RIGHT" })
  const bk = kotak(kh, 16, 122, 296, 6, { fill: ABU, r: 3, nama: "Menuju bonus" })
  kotak(bk, 0, 0, 296 * 8 / 30, 6, { fill: PUTIH, r: 3, nama: "Terisi" })
  teks(kh, "22 hari lagi ke bonus XP streak ke-30", 16, 133, { s: 11, lh: 16, c: SEDANG })
  const kal = kotak(f16, TEPI_X, 246, ISI, 308, { stroke: TEPI, r: 18, nama: "Kalender bulan ini" })
  ikon(kal, "kembali", 14, 14, 18)
  tengah(kal, "Desember 2026", 13, 200, { s: 14, lh: 20, b: true }, 64)
  ikon(kal, "lanjut", 296, 14, 18, TEPI)
  ;["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"].forEach((h, i) => tengah(kal, h, 44, 44, { s: 11, lh: 16, c: ABU }, 10 + i * 44))
  for (let t = 1; t <= 31; t++) { // 1 Desember 2026 jatuh pada hari Selasa
    const ya = t <= 21 && t !== 13, minus = t === 13, tanya = t === 22, kini = t === 23
    const d = kotak(kal, 14 + (t % 7) * 44, 66 + Math.floor(t / 7) * 42, 36, 36, {
      fill: ya ? HITAM : undefined, stroke: minus || kini || tanya ? HITAM : undefined, tebal: kini ? 2.5 : 1.5, putus: tanya, r: 18, nama: "Tanggal " + t,
    })
    if (minus) ikon(d, "kurang", 8, 8, 20, HITAM, 2.5)
    else tengah(d, String(t), 8, 36, { s: 14, lh: 20, m: ya || kini, c: ya ? PUTIH : t > 23 ? TEPI : HITAM })
  }
  const arti: [string, string, number][] = [["ya", "Dijalankan", 18], ["minus", "Terlewat", 122], ["tanya", "Belum diisi", 214]]
  for (const [jenis, label, x] of arti) {
    const k = kotak(kal, x, 284, 14, 14, { fill: jenis === "ya" ? HITAM : undefined, stroke: HITAM, tebal: 1.25, putus: jenis === "tanya", r: 7, nama: "Arti: " + label })
    if (jenis === "tanya") k.dashPattern = [2, 2]
    if (jenis === "minus") ikon(k, "kurang", 2, 2, 10, HITAM, 3)
    teks(kal, label, x + 20, 283, { s: 11, lh: 16, c: ABU })
  }
  const lupa = kotak(f16, TEPI_X, 564, ISI, 84, { stroke: HITAM, tebal: 1.75, r: 14, nama: "Isi kemarin" })
  teks(lupa, "Kemarin belum diisi", 14, 22, { s: 14, lh: 20, b: true })
  teks(lupa, "Bisa diisi sampai malam ini.", 14, 44, { s: 12, c: ABU })
  // Ikrar punya dua tombol, disusun atas bawah seperti di layar 14
  ;(["tambah", "kurang"] as ("tambah" | "kurang")[]).forEach((t, i) => {
    const k = kotak(lupa, 274, 8 + i * 36, 40, 32, { fill: PUTIH, stroke: HITAM, tebal: 1.75, r: 10, nama: "Tombol " + (t === "tambah" ? "+" : "-") })
    ikon(k, t, 11, 7, 18, HITAM, 2)
  })
  const semangat = kotak(f16, TEPI_X, 658, ISI, 66, { fill: MUDA, r: 14, nama: "Pesan penyemangat" })
  ikon(semangat, "hati", 14, 21, 24)
  teks(semangat, "Bangkit lagi, hebat!", 50, 12, { s: 14, lh: 20, b: true })
  teks(semangat, "Terlewat 1 hari, lalu jalan 8 hari beruntun.", 50, 35, { s: 12, c: ABU })
  tombol(f16, "Hapus", TEPI_X, 736, 104, false)
  tombol(f16, "Ubah habit", 130, 736, 214, true, "15")

  // 18 Pilih Class: lembar bawah
  const CLASS: [string, string, string, string][] = [["Scholar", "buku", "Kuliah dan belajar", "Kuliah"], ["Warrior", "pedang", "Pekerjaan", "Kerja"], ["Monk", "hati", "Kesehatan dan diri", "Diri"], ["Druid", "daun", "Hobi dan kreativitas", "Hobi"]]
  function kartuBonus(p: Induk, x: number, y: number) {
    const k = kotak(p, x, y, ISI, 64, { fill: MUDA, r: 16, nama: "Keuntungan class" })
    teks(k, "+20%", 16, 14, { s: 26, lh: 36, b: true })
    teks(k, "XP untuk tugas Kuliah", 104, 12, { s: 14, lh: 20, b: true })
    teks(k, "Tugas sulit: 50 XP menjadi 60 XP", 104, 34, { s: 12, c: ABU })
  }
  function isiPilihClass(f: FrameNode) {
    teks(f, "Karakter", TEPI_X, 34, { s: 24, b: true })
    ke(kotak(f, 0, 0, LEBAR, TINGGI, { fill: "#000000", opacity: 0.45, nama: "Latar redup (ketuk untuk tutup)" }), "<")
    const l = kotak(f, 0, 76, LEBAR, 748, { fill: PUTIH, r: 24, nama: "Lembar bawah" })
    kotak(l, 162, 8, 36, 4, { fill: SEDANG, r: 2, nama: "Pegangan" })
    teks(l, "Pilih Class", TEPI_X, 26, { s: 22, lh: 30, b: true })
    ke(ikon(l, "tutup", 320, 29, 24), "<")
    teks(l, "Kamu sudah level 5. Pilih class sesuai kebiasaanmu.", TEPI_X, 60, { s: 13, lh: 18, c: ABU })
    CLASS.forEach(([nama, ik, ket], i) => {
      const pilih = i === 0
      const k = kotak(l, TEPI_X + (i % 2) * 168, 92 + Math.floor(i / 2) * 232, 160, 222, { fill: pilih ? HITAM : PUTIH, stroke: pilih ? HITAM : TEPI, tebal: 1.5, r: 18, nama: "Class " + nama })
      const g = kotak(k, 34, 18, 92, 92, { fill: pilih ? PUTIH : MUDA, r: 46, nama: "Tempat gambar class" })
      ikon(g, ik, 24, 24, 44, HITAM, 1.5)
      tengah(k, nama, 124, 160, { s: 18, lh: 24, b: true, c: pilih ? PUTIH : HITAM })
      tengah(k, ket, 152, 160, { s: 12, c: pilih ? SEDANG : ABU })
      if (pilih) {
        const d = kotak(k, 48, 182, 64, 24, { fill: PUTIH, r: 12, nama: "Dipilih" })
        tengah(d, "Dipilih", 4, 64, { s: 11, lh: 16, b: true })
      }
    })
    kartuBonus(l, TEPI_X, 558)
    tengah(l, "Class boleh diganti kapan saja.", 632, LEBAR, { s: 12, c: ABU })
    tombol(l, "Jadi Scholar", TEPI_X, 660, ISI, true, "17")
  }
  isiPilihClass(layar("18 Pilih Class"))

  // 18-2 Petunjuk pertama kali: muncul saat Pilih Class pertama kali dibuka
  const f182 = layar("18-2 Petunjuk: Class")
  isiPilihClass(f182)
  for (const n of f182.findAll(x => x.getPluginData(KUNCI) !== "")) n.setPluginData(KUNCI, "")
  ke(kotak(f182, 0, 0, LEBAR, TINGGI, { fill: "#000000", opacity: 0.6, nama: "Latar redup (ketuk untuk lewati)" }), "18")
  // Kartu keuntungan tetap terang, dengan tepi putih di sekelilingnya
  kotak(f182, 8, 626, 344, 80, { fill: PUTIH, r: 22, nama: "Sorotan" })
  kartuBonus(f182, TEPI_X, 634)
  const ptj = kotak(f182, TEPI_X, 306, ISI, 300, { fill: PUTIH, r: 20, nama: "Kotak petunjuk" })
  const panah = figma.createNodeFromSvg(`<svg xmlns="http://www.w3.org/2000/svg" width="28" height="14" viewBox="0 0 28 14"><path d="M0 0h28L14 14z" fill="${PUTIH}"/></svg>`)
  panah.name = "Panah"
  f182.appendChild(panah)
  panah.x = 50
  panah.y = 605
  bulat(ptj, 16, 16, 36, "ide", MUDA, HITAM, 20)
  teks(ptj, "Class", 62, 22, { s: 16, lh: 24, b: true })
  teks(ptj, "Bonus XP 20% untuk tugas yang kategorinya sesuai. Boleh diganti kapan saja.", 16, 62, { s: 13, lh: 19, c: ABU, w: 296 })
  // Contoh: tugas Kuliah yang dikerjakan seorang Scholar
  const contoh = kotak(ptj, 16, 112, 296, 110, { fill: MUDA, r: 14, nama: "Contoh bonus" })
  bulat(contoh, 14, 14, 36, "buku", HITAM, PUTIH, 20)
  teks(contoh, "Scholar", 60, 13, { s: 14, lh: 20, b: true })
  teks(contoh, "Tugas Kuliah, sulit", 60, 33, { s: 12, c: ABU })
  kotak(contoh, 14, 60, 268, 1, { fill: SEDANG, nama: "Garis" })
  teks(contoh, "50 XP", 14, 74, { s: 14, lh: 22, c: ABU, coret: true })
  ikon(contoh, "lanjut", 62, 76, 18)
  teks(contoh, "60 XP", 86, 70, { s: 20, lh: 28, b: true })
  teks(contoh, "+10 XP", 202, 75, { s: 13, lh: 20, m: true, w: 80, rata: "RIGHT" })
  tombol(ptj, "Mengerti", 16, 236, 296, true, "18")

  // 19 Kategori
  const f19 = layar("19 Kategori")
  kepala(f19, "Kategori", "<")
  tengah(f19, "Tugas di kategori class-mu dapat bonus XP 20%.", 76, ISI, { s: 13, lh: 18, c: ABU }, TEPI_X)
  y = judulBagian(f19, 112, "Bawaan", "4")
  CLASS.forEach(([nama, ik, , kat], i) => {
    const k = kotak(f19, TEPI_X + (i % 2) * 168, y + 4 + Math.floor(i / 2) * 118, 160, 106, { fill: MUDA, r: 16, nama: "Kategori " + kat })
    bulat(k, 14, 14, 40, ik, PUTIH, HITAM, 24)
    teks(k, kat, 14, 60, { s: 16, lh: 22, b: true })
    teks(k, "Class " + nama, 14, 82, { s: 12, c: ABU })
  })
  y = judulBagian(f19, y + 260, "Buatan sendiri", "2")
  const sendiri: [string, string, string][] = [["Organisasi", "Warrior", "pedang"], ["Merawat tanaman", "Druid", "daun"]]
  for (const [nama, kelas, ik] of sendiri) {
    const k = kotak(f19, TEPI_X, y + 4, ISI, 64, { stroke: TEPI, r: 16, nama: "Kategori " + nama })
    bulat(k, 12, 12, 40, ik, MUDA, HITAM, 24)
    teks(k, nama, 66, 11, { s: 15, lh: 21, b: true })
    teks(k, "Class " + kelas, 66, 34, { s: 12, c: ABU })
    ikon(k, "titik", 294, 21, 22, HITAM, 2.5)
    y += 74
  }
  const tk = kotak(f19, TEPI_X, y + 8, ISI, 52, { stroke: ABU, tebal: 1.5, putus: true, r: 16, nama: "Tambah kategori" })
  ikon(tk, "tambah", 90, 17, 18)
  teks(tk, "Tambah kategori", 116, 16, { s: 14, lh: 20, m: true })
  teks(f19, "Kategori bawaan tidak bisa dihapus.", TEPI_X, y + 74, { s: 12, c: ABU })

  // 20 Akun dan Sinkronisasi: tersimpan, dan saat offline
  function akun(f: FrameNode, offline: boolean) {
    kepala(f, "Akun dan Sinkronisasi", "17")
    const k = kotak(f, TEPI_X, 80, ISI, 84, { fill: MUDA, r: 18, nama: "Akun" })
    bulat(k, 14, 14, 56, "orang", SEDANG, HITAM, 32)
    teks(k, "Arka", 84, 18, { s: 18, lh: 24, b: true })
    teks(k, "arka@contoh.ac.id", 84, 44, { s: 13, lh: 18, c: ABU })

    const s = kotak(f, TEPI_X, 180, ISI, 260, { fill: PUTIH, stroke: HITAM, tebal: 1.75, r: 18, nama: "Status sinkronisasi" })
    ke(s, offline ? "20" : "20-2") // ketuk untuk membandingkan dua keadaan
    // HP dan web, dihubungkan lambang status
    const hp = kotak(s, 46, 28, 52, 88, { fill: PUTIH, stroke: HITAM, tebal: 1.75, r: 10, nama: "Android" })
    const web = kotak(s, 208, 36, 90, 72, { fill: PUTIH, stroke: HITAM, tebal: 1.75, r: 10, nama: "Web" })
    kotak(web, 0, 16, 90, 1.5, { fill: HITAM, nama: "Garis jendela" })
    for (let i = 0; i < 3; i++) {
      kotak(hp, 10, 24 + i * 18, 32, 6, { fill: SEDANG, r: 3, nama: "Baris" })
      kotak(web, 12, 27 + i * 14, 66, 6, { fill: offline && i === 2 ? PUTIH : SEDANG, stroke: offline && i === 2 ? TEPI : undefined, r: 3, nama: "Baris" })
    }
    kotak(s, 98, 71, 110, 2, offline ? { stroke: TEPI, putus: true, nama: "Terputus" } : { fill: HITAM, nama: "Terhubung" })
    bulat(s, 129, 48, 48, offline ? "putus" : "centang", offline ? PUTIH : HITAM, offline ? HITAM : PUTIH, 28).strokes = [cat(HITAM)]
    tengah(s, "Android", 122, 80, { s: 11, lh: 16, c: ABU }, 32)
    tengah(s, "Web", 122, 90, { s: 11, lh: 16, c: ABU }, 208)
    tengah(s, offline ? "Offline, 3 perubahan menunggu" : "Semua tersimpan", 158, ISI, { s: 18, lh: 24, b: true })
    tengah(s, offline ? "Tetap bisa dipakai. Perubahan terkirim\nsendiri saat internet kembali." : "Data di Android dan web sudah sama.\nTerakhir sinkron: baru saja.", 188, ISI, { s: 13, lh: 19, c: ABU })

    if (offline) {
      let y = judulBagian(f, 458, "Menunggu dikirim", "3")
      for (const [ik, isi] of [["centang", "Bayar tagihan internet selesai"], ["tambah", "Tugas baru: Beli token listrik"], ["ulang", "Minum obat dijalankan"]]) {
        const r = baris(f, y, 44, "Menunggu: " + isi)
        ikon(r, ik, 0, 12, 20)
        teks(r, isi, 32, 12, { s: 14, lh: 20 })
        y += 44
      }
      const tanda = kotak(f, 142, 6, 76, 20, { fill: HITAM, r: 10, nama: "Tanda offline" })
      tengah(tanda, "Offline", 2, 76, { s: 11, lh: 16, b: true, c: PUTIH })
    } else {
      const p = kotak(f, TEPI_X, 456, ISI, 72, { fill: MUDA, r: 18, nama: "Data pribadi" })
      ikon(p, "gembok", 18, 23, 26)
      teks(p, "Hanya kamu yang bisa melihat", 58, 14, { s: 14, lh: 20, b: true })
      teks(p, "Data tiap akun disimpan terpisah.", 58, 37, { s: 12, c: ABU })
    }
    tombol(f, "Keluar", TEPI_X, 736, ISI, false, offline ? "20-3" : "01") // popup hanya muncul kalau ada yang belum terkirim
  }
  akun(layar("20 Akun dan Sinkronisasi: tersimpan"), false)
  akun(layar("20-2 Akun dan Sinkronisasi: offline"), true)

  // 20-3 Popup Keluar: hanya kalau masih ada perubahan yang belum terkirim
  const f203 = layar("20-3 Popup Keluar: perubahan belum tersimpan")
  akun(f203, true)
  for (const n of f203.findAll(x => x.getPluginData(KUNCI) !== "")) n.setPluginData(KUNCI, "") // latar tidak bisa diketuk
  ke(kotak(f203, 0, 0, LEBAR, TINGGI, { fill: "#000000", opacity: 0.55, nama: "Latar redup (ketuk untuk batal)" }), "20-2")
  const popKeluar = kotak(f203, 28, 226, 304, 328, { fill: PUTIH, r: 24, nama: "Popup Keluar" })
  bulat(popKeluar, 124, 24, 56, "putus", MUDA, HITAM, 28)
  tengah(popKeluar, "3 perubahan belum\ntersimpan di server", 94, 264, { s: 17, lh: 24, b: true }, 20)
  tengah(popKeluar, "Kalau keluar sekarang, ketiganya hilang. Sambungkan internet dulu.", 150, 256, { s: 13, lh: 19, c: ABU }, 24)
  tombol(popKeluar, "Batal", 20, 210, 264, true, "20-2")
  tombol(popKeluar, "Tetap keluar dan buang perubahan", 20, 264, 264, false, "01")

  // 23 Naik Level: popup di atas Hari Ini
  const f23 = layar("23 Naik Level")
  teks(f23, "Hari Ini", TEPI_X, 52, { s: 24, b: true })
  kotak(f23, TEPI_X, 96, ISI, 72, { fill: MUDA, r: 12, nama: "Kartu karakter" })
  for (let i = 0; i < 9; i++) {
    kotakCentang(f23, TEPI_X, 200 + i * 56, i < 3)
    kotak(f23, 50, 207 + i * 56, 180 - (i % 3) * 30, 8, { fill: SEDANG, r: 4, nama: "Tugas" })
  }
  kotak(f23, 0, 0, LEBAR, TINGGI, { fill: "#000000", opacity: 0.55, nama: "Latar redup" })
  const pop = kotak(f23, 28, 148, 304, 500, { fill: PUTIH, r: 28, nama: "Popup Naik Level" })
  kotak(pop, 52, 28, 200, 200, { stroke: TEPI, tebal: 1.5, putus: true, r: 100, nama: "Lingkaran luar" })
  const tokoh23 = kotak(pop, 82, 58, 140, 140, { fill: SEDANG, stroke: HITAM, tebal: 2, r: 70, nama: "Tempat gambar karakter" })
  ikon(tokoh23, "orang", 32, 30, 76, HITAM, 1.25)
  for (const [x, y, d] of [[34, 60, 10], [58, 30, 6], [250, 44, 12], [264, 96, 6], [36, 176, 7], [258, 180, 9]]) kotak(pop, x, y, d, d, { fill: HITAM, r: d / 2, nama: "Percikan" })
  const lv23 = kotak(pop, 92, 182, 120, 36, { fill: HITAM, r: 18, nama: "Level" })
  tengah(lv23, "Level 4 → 5", 9, 120, { s: 14, lh: 18, b: true, c: PUTIH })
  tengah(pop, "Naik level!", 248, 304, { s: 28, lh: 36, b: true })
  tengah(pop, "Kerja kerasmu terbayar, Arka.", 288, 304, { s: 14, lh: 20, c: ABU })
  const buka = kotak(pop, 20, 322, 264, 48, { fill: MUDA, r: 14, nama: "Yang terbuka" })
  ikon(buka, "pedang", 16, 12, 24)
  teks(buka, "Terbuka: pilihan class", 50, 14, { s: 13, lh: 20, m: true })
  tombol(pop, "Pilih Class", 20, 384, 264, true, "18")
  const nanti23 = ke(kotak(pop, 20, 440, 264, 40, { nama: "Nanti saja" }), "04-1")
  tengah(nanti23, "Nanti saja", 10, 264, { s: 14, lh: 20, m: true, c: ABU, garis: true })

  // ---------- Versi web (1280 x 800), di baris kedua ----------
  const LEBAR_WEB = 1280, SISI = 220
  let urutanWeb = 0
  function layarWeb(nama: string, aktif: number) {
    const f = kotak(section, 80 + urutanWeb++ * (LEBAR_WEB + 80), 230 + TINGGI + 120, LEBAR_WEB, TINGGI, { fill: WARNA_LAYAR, stroke: HITAM, tebal: 1.5, r: 16, nama })
    f.clipsContent = true
    daftarLayar.push(f)
    // Menu di sisi kiri menggantikan menu bawah
    const m = kotak(f, 0, 0, SISI, TINGGI, { fill: MUDA, nama: "Menu kiri" })
    const logo = kotak(m, 20, 24, 36, 36, { fill: HITAM, r: 10, nama: "Tempat logo" })
    ikon(logo, "centang", 8, 8, 20, PUTIH, 2.5)
    teks(m, "RN Quest Log", 66, 32, { s: 14, lh: 20, b: true })
    const tambah = kotak(m, 16, 84, 188, 44, { fill: HITAM, r: 12, nama: "Tambah tugas" })
    ikon(tambah, "tambah", 24, 13, 18, PUTIH, 2)
    teks(tambah, "Tambah tugas", 52, 12, { s: 14, lh: 20, b: true, c: PUTIH })
    const tab: [string, string, string][] = [["matahari", "Hari Ini", "W04"], ["kalender", "Weekly", "W08"], ["ulang", "Habit", ""], ["orang", "Karakter", ""]]
    tab.forEach(([ik, label, tujuan], i) => {
      const t = kotak(m, 12, 148 + i * 48, 196, 42, { fill: i === aktif ? PUTIH : undefined, stroke: i === aktif ? TEPI : undefined, r: 12, nama: "Tab " + label })
      ikon(t, ik, 14, 10, 22, i === aktif ? HITAM : ABU)
      teks(t, label, 48, 11, { s: 14, lh: 20, b: i === aktif, c: i === aktif ? HITAM : ABU })
      if (tujuan && i !== aktif) ke(t, tujuan)
    })
    const a = kotak(m, 12, 720, 196, 60, { fill: PUTIH, r: 14, nama: "Akun dan status sinkron" })
    bulat(a, 8, 13, 34, "orang", SEDANG, HITAM, 20)
    teks(a, "Arka", 48, 11, { s: 14, lh: 18, b: true })
    ikon(a, "centang", 47, 33, 13, HITAM, 3)
    teks(a, "Semua tersimpan", 62, 31, { s: 11, lh: 16, c: ABU })
    // Pengganti gerakan tarik ke bawah di HP
    const sg = kotak(a, 158, 15, 30, 30, { stroke: TEPI, tebal: 1.5, r: 10, nama: "Tombol refresh" })
    ikon(sg, "ulang", 6, 6, 18, HITAM, 2)
    return f
  }
  function tugasWeb(p: Induk, x: number, y: number, w: number, nama: string, ket: string, o: { beres?: boolean, pilih?: boolean, label?: string } = {}) {
    const k = kotak(p, x, y, w, 58, { fill: o.pilih ? MUDA : PUTIH, stroke: o.pilih ? HITAM : TEPI, tebal: o.pilih ? 1.75 : 1, r: 12, nama: "Tugas: " + nama })
    kotakCentang(k, 14, 18, !!o.beres)
    teks(k, nama, 48, 9, { s: 14, lh: 20, m: true, c: o.beres ? ABU : HITAM, coret: o.beres })
    teks(k, ket, 48, 31, { s: 12, c: ABU })
    if (o.label) {
      const l = ke(kotak(k, w - 76, 18, 62, 22, { fill: PUTIH, stroke: ABU, r: 11, nama: "Label questline" }), "W13")
      tengah(l, o.label, 3, 62, { s: 11, lh: 16 })
    }
  }
  function judulWeb(p: Induk, x: number, y: number, w: number, kiri: string, kanan = "") {
    teks(p, kiri, x, y, { s: 14, lh: 20, b: true })
    if (kanan) teks(p, kanan, x + w - 200, y + 1, { s: 12, lh: 18, c: ABU, w: 200, rata: "RIGHT" })
    return y + 28
  }

  // W04 Hari Ini: daftar di tengah, Detail Tugas di panel kanan
  const w4 = layarWeb("W04 Web: Hari Ini", 0)
  teks(w4, "Rabu, 23 Desember", 248, 24, { s: 13, lh: 18, c: ABU })
  teks(w4, "Hari Ini", 248, 42, { s: 28, lh: 36, b: true })
  const cariW = kotak(w4, 640, 36, 220, 40, { stroke: TEPI, r: 12, nama: "Cari" })
  ikon(cariW, "cari", 12, 10, 20, ABU)
  teks(cariW, "Cari tugas", 42, 10, { s: 13, lh: 20, c: ABU })
  const kw = kotak(w4, 248, 92, 612, 76, { fill: HITAM, r: 16, nama: "Kartu karakter" })
  bulat(kw, 16, 14, 48, "orang", PUTIH, HITAM, 28)
  teks(kw, "Level 4 · Novice", 80, 14, { s: 14, lh: 20, b: true, c: PUTIH })
  teks(kw, "120 / 400 XP", 250, 15, { s: 12, lh: 18, c: SEDANG, w: 100, rata: "RIGHT" })
  const bw = kotak(kw, 80, 46, 270, 8, { fill: ABU, r: 4, nama: "Batang XP" })
  kotak(bw, 0, 0, 270 * 120 / 400, 8, { fill: PUTIH, r: 4, nama: "XP terisi" })
  ikon(kw, "api", 388, 25, 26, PUTIH, 2)
  teks(kw, "5 hari", 422, 17, { s: 15, lh: 20, b: true, c: PUTIH })
  teks(kw, "Api semangat", 422, 40, { s: 11, lh: 16, c: SEDANG })
  teks(kw, "2 / 3", 524, 17, { s: 15, lh: 20, b: true, c: PUTIH })
  teks(kw, "Daily Quest", 524, 40, { s: 11, lh: 16, c: SEDANG })
  y = judulWeb(w4, 248, 186, 612, "Fokus", "1 dari 3 selesai")
  tugasWeb(w4, 248, y, 612, "Tulis latar belakang", "Sub-tugas 2/5 · tenggat Jum", { pilih: true, label: "Skripsi" })
  tugasWeb(w4, 248, y + 66, 612, "Kirim laporan mingguan", "Kerja · sedang, 25 XP")
  tugasWeb(w4, 248, y + 132, 612, "Bayar tagihan internet", "Selesai · +10 XP", { beres: true })
  y += 208
  judulWeb(w4, 248, y, 298, "Terlambat", "1")
  y = judulWeb(w4, 562, y, 298, "Tugas lain", "1")
  tugasWeb(w4, 248, y, 298, "Balas email dosen", "Kuliah · tenggat kemarin")
  tugasWeb(w4, 562, y, 298, "Pesan tiket kereta", "Diri · tenggat besok")
  y = judulWeb(w4, 248, y + 78, 612, "Habit hari ini", "1 dari 4")
  const hw: [string, string, string, string, ("tambah" | "kurang")[], number][] = [
    ["buku", "Membaca", "Latihan", "4", ["tambah"], -1], ["barbel", "Olahraga", "Latihan", "0", ["tambah"], -1],
    ["pil", "Minum obat", "Ikrar", "12", ["tambah", "kurang"], 0], ["matahari", "Ibadah pagi", "Ikrar", "8", ["tambah", "kurang"], -1],
  ]
  hw.forEach(([ik, nama, tipe, streak, tb, aktif], i) => {
    const k = kotak(w4, 248 + i * 155, y, 147, 138, { stroke: TEPI, r: 14, nama: "Habit: " + nama })
    bulat(k, 12, 12, 36, ik, MUDA, HITAM, 22)
    ikon(k, "api", 94, 20, 18, streak === "0" ? ABU : HITAM, 2)
    teks(k, streak, 114, 17, { s: 17, lh: 24, b: true, c: streak === "0" ? ABU : HITAM })
    teks(k, nama, 12, 54, { s: 13, lh: 18, b: true })
    teks(k, tipe, 12, 72, { s: 11, lh: 16, c: ABU })
    // + di atas, - di bawah, sama dengan versi HP
    tb.forEach((t, j) => {
      const b = kotak(k, 95, 56 + j * 38, 40, 32, { fill: j === aktif ? HITAM : PUTIH, stroke: HITAM, tebal: 1.75, r: 10, nama: "Tombol " + (t === "tambah" ? "+" : "-") })
      ikon(b, t, 11, 7, 18, j === aktif ? PUTIH : HITAM, 2)
    })
  })
  // Panel kanan menggantikan lembar bawah
  const pn = kotak(w4, 884, 0, 396, TINGGI, { fill: PUTIH, nama: "Panel Detail Tugas" })
  kotak(pn, 0, 0, 1.5, TINGGI, { fill: TEPI, nama: "Garis panel" })
  teks(pn, "Detail Tugas", 24, 30, { s: 14, lh: 20, m: true, c: ABU })
  ikon(pn, "tutup", 348, 28, 24)
  kotakCentang(pn, 24, 74, false, 26)
  teks(pn, "Tulis latar belakang", 62, 72, { s: 20, lh: 28, b: true })
  const rinci: [string, string][] = [["Dikerjakan", "Hari ini"], ["Tenggat", "Jum, 25 Des"], ["Kesulitan", "Sulit · 50 XP"], ["Kategori", "Kuliah"], ["Questline", "Skripsi · Bab 1"]]
  rinci.forEach(([a, b], i) => {
    const r = kotak(pn, 24, 120 + i * 42, 348, 42, { nama: "Rincian: " + a })
    kotak(r, 0, 41, 348, 1, { fill: GARIS, nama: "Garis" })
    teks(r, a, 0, 11, { s: 13, lh: 20, c: ABU })
    teks(r, b, 148, 11, { s: 13, lh: 20, m: true, w: 200, rata: "RIGHT" })
    if (a === "Questline") ke(r, "W13")
  })
  y = judulWeb(pn, 24, 354, 348, "Sub-tugas", "2 dari 5")
  const subs: [string, boolean][] = [["Kumpulkan data awal", true], ["Tulis masalah utama", true], ["Tulis alasan penelitian", false], ["Tambah kutipan", false], ["Rapikan bahasa", false]]
  for (const [nama, beres] of subs) {
    kotakCentang(pn, 24, y + 8, beres, 20)
    teks(pn, nama, 56, y + 8, { s: 14, lh: 20, c: beres ? ABU : HITAM, coret: beres })
    y += 38
  }
  ikon(pn, "tambah", 25, y + 9, 18, ABU)
  teks(pn, "Tambah sub-tugas", 56, y + 8, { s: 14, lh: 20, c: ABU })
  teks(pn, "Catatan", 24, y + 48, { s: 12, c: ABU })
  teks(pn, "Pakai format kampus", 24, y + 68, { s: 14, lh: 20 })
  tombol(pn, "Hapus", 24, 728, 100, false)
  tombol(pn, "Selesai", 136, 728, 236, true)

  // W08 Minggu: tujuh hari berdampingan
  const w8 = layarWeb("W08 Web: Minggu", 1)
  teks(w8, "Weekly", 248, 30, { s: 28, lh: 36, b: true })
  const sg = kotak(w8, 376, 29, 240, 40, { fill: MUDA, r: 12, nama: "Pilihan Minggu | Questline" })
  const s1 = kotak(sg, 4, 4, 116, 32, { fill: HITAM, r: 9, nama: "Minggu (aktif)" })
  tengah(s1, "Minggu", 7, 116, { s: 13, lh: 18, b: true, c: PUTIH })
  const s2 = ke(kotak(sg, 120, 4, 116, 32, { r: 9, nama: "Questline" }), "W13")
  tengah(s2, "Questline", 7, 116, { s: 13, lh: 18, m: true, c: ABU })
  function tombolWeb(p: Induk, label: string, x: number, y: number, w: number, utama: boolean) {
    const k = kotak(p, x, y, w, 40, { fill: utama ? HITAM : PUTIH, stroke: HITAM, tebal: 1.5, r: 12, nama: "Tombol " + label })
    tengah(k, label, 11, w, { s: 13, lh: 18, b: true, c: utama ? PUTIH : HITAM })
    return k
  }
  tombolWeb(w8, "Paket Persiapan", 792, 29, 142, false)
  tombolWeb(w8, "Review Minggu", 942, 29, 134, false)
  tombolWeb(w8, "Rencanakan Minggu", 1084, 29, 168, true)
  y = judulWeb(w8, 248, 92, 1004, "Fokus minggu ini", "1 dari 3 beres")
  const fk: [string, string, number, boolean][] = [["Kumpul bab 1", "3 dari 5 tugas", 0.6, false], ["Laporan mingguan", "Hari ini", 0, false], ["Beres-beres kos", "Selesai", 1, true]]
  fk.forEach(([nama, ket, isi, beres], i) => {
    const k = kotak(w8, 248 + i * 338, y, 328, 72, { fill: MUDA, r: 14, nama: "Fokus: " + nama })
    kotakCentang(k, 14, 14, beres)
    teks(k, nama, 48, 14, { s: 14, lh: 20, b: true, c: beres ? ABU : HITAM, coret: beres })
    teks(k, ket, 194, 16, { s: 12, c: ABU, w: 120, rata: "RIGHT" })
    const b = kotak(k, 14, 50, 300, 6, { fill: SEDANG, r: 3, nama: "Kemajuan" })
    if (isi) kotak(b, 0, 0, 300 * isi, 6, { fill: HITAM, r: 3, nama: "Terisi" })
  })
  ikon(w8, "kembali", 246, 212, 20)
  teks(w8, "21 – 27 Desember 2026", 272, 212, { s: 15, lh: 20, b: true })
  ikon(w8, "lanjut", 448, 212, 20)
  const minggu: [string, string, [string, string, boolean][]][] = [
    ["Sen", "21", [["Rapikan catatan", "Kuliah", true], ["Bayar kos", "Diri", true], ["Beres-beres kos", "Diri", true]]],
    ["Sel", "22", [["Rapat tim", "Kerja", true], ["Belanja", "Diri", true]]],
    ["Rab", "23", [["Tulis latar belakang", "Skripsi", false], ["Kirim laporan", "Kerja", false], ["Bayar tagihan", "Diri", true], ["Balas email dosen", "Kuliah", false]]],
    ["Kam", "24", [["Rapat tim", "Kerja", false], ["Revisi bab 1", "Skripsi", false]]],
    ["Jum", "25", [["Kumpul bab 1", "Skripsi", false]]],
    ["Sab", "26", [["Cuci motor", "Diri", false]]],
    ["Min", "27", [["Belanja bulanan", "Diri", false]]],
  ]
  minggu.forEach(([h, t, isi], i) => {
    const kini = i === 2, w = 136
    const k = kotak(w8, 248 + i * 144.6, 244, w, 424, { fill: kini ? PUTIH : MUDA, stroke: kini ? HITAM : undefined, tebal: 2, r: 14, nama: "Hari " + h })
    teks(k, h, 12, 15, { s: 13, lh: 20, b: true, c: kini ? HITAM : ABU })
    const b = kotak(k, w - 42, 9, 32, 32, { fill: kini ? HITAM : undefined, r: 16, nama: "Tanggal " + t })
    tengah(b, t, 6, 32, { s: 14, lh: 20, b: true, c: kini ? PUTIH : HITAM })
    isi.forEach(([nama, kat, beres], j) => {
      const c = kotak(k, 8, 50 + j * 74, w - 16, 66, { fill: PUTIH, stroke: beres && !kini ? undefined : TEPI, r: 10, nama: "Tugas: " + nama })
      kotakCentang(c, 8, 9, beres, 16)
      teks(c, nama, 30, 8, { s: 12, lh: 16, m: true, w: 86, c: beres ? ABU : HITAM, coret: beres })
      teks(c, kat, 30, 44, { s: 11, lh: 14, c: ABU })
      if (kat === "Skripsi") ke(c, "W13")
    })
    if (kini) {
      teks(k, "+ 2 lainnya", 12, 352, { s: 12, m: true, c: ABU, garis: true })
      ke(k, "W04")
    }
    ikon(k, "tambah", w / 2 - 9, 394, 18, ABU)
  })
  const bd = kotak(w8, 248, 684, 1004, 92, { stroke: ABU, tebal: 1.5, putus: true, r: 14, nama: "Belum dijadwalkan" })
  teks(bd, "Belum dijadwalkan (2)", 16, 14, { s: 14, lh: 20, b: true })
  teks(bd, "Tarik ke salah satu hari untuk menjadwalkan.", 180, 16, { s: 12, c: ABU })
  barisPil(bd, ["Servis laptop", "Baca buku"], 16, 44, -1, 34)

  // W13 Detail Questline: milestone berdampingan
  const w13 = layarWeb("W13 Web: Detail Questline", 1)
  const bl = ke(kotak(w13, 248, 26, 120, 24, { nama: "Kembali ke Weekly" }), "W08")
  ikon(bl, "kembali", -4, 3, 18, ABU)
  teks(bl, "Weekly", 18, 2, { s: 13, lh: 20, m: true, c: ABU })
  teks(w13, "Skripsi", 248, 54, { s: 30, lh: 38, b: true })
  teks(w13, "Kuliah · tenggat Rab, 30 Jun 2027 · Hasil akhir: lulus sidang skripsi", 248, 94, { s: 13, lh: 18, c: ABU })
  ikon(w13, "titik", 1230, 60, 24, HITAM, 2.5)
  const pg = ke(kotak(w13, 248, 128, 420, 116, { fill: MUDA, r: 18, nama: "Kemajuan" }), "W13-2") // ketuk untuk membandingkan dua bentuk
  teks(pg, "27%", 20, 16, { s: 32, lh: 40, b: true })
  teks(pg, "3 dari 11 tugas selesai", 104, 30, { s: 13, lh: 18, c: ABU })
  const pb = kotak(pg, 20, 76, 380, 12, { fill: SEDANG, r: 6, nama: "Batang kemajuan" })
  kotak(pb, 0, 0, 380 * 3 / 11, 12, { fill: HITAM, r: 6, nama: "Terisi" })
  const nx = kotak(w13, 684, 128, 568, 116, { fill: HITAM, r: 18, nama: "Langkah berikutnya" })
  teks(nx, "Langkah berikutnya", 20, 16, { s: 12, lh: 18, c: SEDANG })
  kotak(nx, 20, 48, 28, 28, { stroke: PUTIH, tebal: 2, r: 8, nama: "Centang: belum" })
  teks(nx, "Tulis latar belakang", 62, 42, { s: 19, lh: 26, b: true, c: PUTIH })
  teks(nx, "Bab 1 · hari ini · sub-tugas 2/5", 62, 72, { s: 12, c: SEDANG })
  const kr = ke(kotak(nx, 340, 38, 208, 44, { fill: PUTIH, r: 12, nama: "Kirim ke minggu ini" }), "W08")
  tengah(kr, "Kirim 1 tugas ke minggu ini", 13, 208, { s: 13, lh: 18, b: true })
  judulWeb(w13, 248, 266, 1004, "Milestone", "0 dari 4 selesai")
  const ms: [string, string, number, [string, string, boolean][]][] = [
    ["1. Bab 1", "3 dari 5", 0.6, [["Tentukan judul", "", true], ["Cari 5 jurnal", "", true], ["Susun kerangka bab 1", "", true], ["Tulis latar belakang", "Hari ini", false], ["Revisi bab 1", "Belum dijadwalkan", false]]],
    ["2. Bab 2", "0 dari 6", 0, [["Susun kerangka bab 2", "", false], ["Cari jurnal metode", "", false], ["Tulis landasan teori", "", false], ["Tulis metode", "", false], ["Buat bagan alur", "", false], ["Revisi bab 2", "", false]]],
    ["3. Bab 3", "Belum ada tugas", 0, []],
    ["4. Sidang", "Belum ada tugas", 0, []],
  ]
  ms.forEach(([nama, jml, isi, daftar], i) => {
    const k = kotak(w13, 248 + i * 253, 298, 245, 478, { fill: i === 0 ? PUTIH : MUDA, stroke: i === 0 ? HITAM : undefined, tebal: 1.75, r: 16, nama: "Milestone " + nama })
    teks(k, nama, 14, 14, { s: 15, lh: 20, b: true })
    teks(k, jml, 111, 15, { s: 12, lh: 18, c: ABU, w: 120, rata: "RIGHT" })
    const b = kotak(k, 14, 44, 217, 6, { fill: SEDANG, r: 3, nama: "Kemajuan" })
    if (isi) kotak(b, 0, 0, 217 * isi, 6, { fill: HITAM, r: 3, nama: "Terisi" })
    daftar.forEach(([n, ket, beres], j) => {
      const c = kotak(k, 10, 62 + j * 60, 225, 52, { fill: PUTIH, stroke: TEPI, r: 10, nama: "Tugas: " + n })
      kotakCentang(c, 12, 16, beres, 20)
      teks(c, n, 42, ket ? 7 : 16, { s: 13, lh: 20, m: true, c: beres ? ABU : HITAM, coret: beres })
      if (ket) teks(c, ket, 42, 28, { s: 11, lh: 16, c: ABU })
    })
    if (!daftar.length) {
      ikon(k, "ide", 108, 170, 28, ABU)
      tengah(k, "Isi setelah bab sebelumnya\nhampir selesai.", 206, 245, { s: 12, lh: 18, c: ABU })
    }
    const t = kotak(k, 10, 430, 225, 38, { stroke: ABU, tebal: 1.25, putus: true, r: 10, nama: "Tambah tugas" })
    ikon(t, "tambah", 54, 11, 16, ABU)
    teks(t, "Tambah tugas", 78, 9, { s: 13, lh: 20, c: ABU })
  })

  // W13-2 Detail Questline, bentuk Daftar: satu kolom untuk tiap mata kuliah
  const w132 = layarWeb("W13-2 Web: Detail Questline bentuk Daftar", 1)
  const bl2 = ke(kotak(w132, 248, 26, 120, 24, { nama: "Kembali ke Weekly" }), "W08")
  ikon(bl2, "kembali", -4, 3, 18, ABU)
  teks(bl2, "Weekly", 18, 2, { s: 13, lh: 20, m: true, c: ABU })
  teks(w132, "UAS Semester 5", 248, 54, { s: 30, lh: 38, b: true })
  teks(w132, "Kuliah · tenggat Jum, 8 Jan 2027", 248, 94, { s: 13, lh: 18, c: ABU })
  ikon(w132, "titik", 1230, 60, 24, HITAM, 2.5)
  const kp = ke(kotak(w132, 248, 128, 1004, 100, { fill: HITAM, r: 18, nama: "Kemajuan" }), "W13")
  teks(kp, "6", 24, 20, { s: 48, lh: 58, b: true, c: PUTIH })
  teks(kp, "dari 9 tugas selesai", 66, 48, { s: 15, lh: 22, c: SEDANG })
  const kb = kotak(kp, 250, 45, 460, 12, { fill: ABU, r: 6, nama: "Batang kemajuan" })
  kotak(kb, 0, 0, 460 * 6 / 9, 12, { fill: PUTIH, r: 6, nama: "Terisi" })
  teks(kp, "Tenggat terdekat", 750, 22, { s: 12, lh: 18, c: SEDANG })
  teks(kp, "Presentasi database", 750, 40, { s: 16, lh: 22, b: true, c: PUTIH })
  teks(kp, "Sen, 28 Des", 750, 63, { s: 12, lh: 18, c: SEDANG })
  judulWeb(w132, 248, 250, 1004, "Kelompok", "3 mata kuliah")
  const matkul: [string, [string, string, boolean][]][] = [
    ["Basis Data", [["Rancang ERD", "Sen, 14 Des", true], ["Normalisasi tabel", "Jum, 18 Des", true], ["Laporan praktikum", "Sel, 22 Des", true], ["Presentasi database", "Sen, 28 Des", false]]],
    ["Pemrograman Mobile", [["Rancang wireframe", "Rab, 16 Des", true], ["Buat prototype", "Sen, 21 Des", true], ["Demo aplikasi", "Rab, 6 Jan", false]]],
    ["Statistika", [["Latihan soal bab 5", "Kam, 17 Des", true], ["Rangkuman materi", "Jum, 8 Jan", false]]],
  ]
  matkul.forEach(([nama, isi], i) => {
    const beres = isi.filter(t => t[2]).length
    const k = kotak(w132, 248 + i * 292, 282, 280, 122 + isi.length * 66, { fill: PUTIH, stroke: TEPI, tebal: 1.5, r: 16, nama: "Kelompok: " + nama })
    teks(k, nama, 16, 14, { s: 16, lh: 22, b: true })
    teks(k, `${beres} dari ${isi.length}`, 168, 16, { s: 12, lh: 18, m: true, c: ABU, w: 72, rata: "RIGHT" })
    ikon(k, "titik", 246, 15, 20, HITAM, 2.5)
    const b = kotak(k, 16, 46, 248, 6, { fill: SEDANG, r: 3, nama: "Kemajuan" })
    kotak(b, 0, 0, 248 * beres / isi.length, 6, { fill: HITAM, r: 3, nama: "Terisi" })
    isi.forEach(([n, tenggat, selesai], j) => {
      const c = kotak(k, 10, 64 + j * 66, 260, 58, { fill: selesai ? MUDA : PUTIH, stroke: selesai ? undefined : HITAM, tebal: 1.5, r: 12, nama: "Tugas: " + n })
      kotakCentang(c, 12, 18, selesai, 22)
      teks(c, n, 46, 9, { s: 14, lh: 20, m: !selesai, c: selesai ? ABU : HITAM, coret: selesai })
      teks(c, tenggat, 46, 31, { s: 12, c: ABU, coret: selesai })
    })
    const t = kotak(k, 10, 68 + isi.length * 66, 260, 42, { stroke: ABU, tebal: 1.25, putus: true, r: 12, nama: "Tambah tugas" })
    ikon(t, "tambah", 72, 13, 16, ABU)
    teks(t, "Tambah tugas", 96, 11, { s: 13, lh: 20, c: ABU })
  })
  const tkl = kotak(w132, 1124, 282, 128, 122, { stroke: ABU, tebal: 1.5, putus: true, r: 16, nama: "Tambah kelompok" })
  ikon(tkl, "tambah", 52, 26, 24, ABU)
  tengah(tkl, "Tambah\nkelompok", 62, 128, { s: 13, lh: 19, m: true, c: ABU })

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
    const barisAsal = daftarLayar.map(f => f.y) // baris tiap layar menurut susunan script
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
    // Kalau ada layar tambahan: sisipkan sesuai urutan di barisnya, atau taruh di ujung kanan bila letaknya sudah diatur sendiri.
    if (ditambah.length && satuBaris) daftarLayar.forEach((f, i) => { f.x = kiri + i * (LEBAR + 80); f.y = atas })
    else {
      // Beberapa baris, misalnya layar HP di atas dan layar web di bawah. Tiap baris ditata sendiri.
      const nomorBaris = Array.from(new Set(barisAsal))
      for (const b of nomorBaris) {
        const anggota = pasangan.map((p, i) => ({ f: daftarLayar[i], tambahan: !p.asal, b: barisAsal[i] })).filter(a => a.b === b)
        const tetap = anggota.filter(a => !a.tambahan).map(a => a.f)
        if (tetap.length === anggota.length) continue
        const y = tetap.length ? tetap[0].y : Math.max(...letak.map(f => f.y + f.height)) + 120
        const rata = tetap.every(f => Math.abs(f.y - y) < 1)
        let x = rata && tetap.length ? Math.min(...tetap.map(f => f.x)) : tetap.length ? Math.max(...tetap.map(f => f.x + f.width)) + 80 : kiri
        for (const a of anggota) if (rata || a.tambahan) { a.f.x = x; a.f.y = y; x += a.f.width + 80 }
      }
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
} })()
