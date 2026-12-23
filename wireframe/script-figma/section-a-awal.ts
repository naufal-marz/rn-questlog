// Wireframe section A. Awal (8 gambar)
// Cara pakai: di Scripter tekan + (script baru), tempel seluruh isi file ini, lalu tekan Run.
// Kalau section ini sudah ada di halaman yang dibuka, isi setiap layarnya ditimpa di tempat yang sama.
// Perubahan yang kamu buat sendiri DI DALAM layar ikut tertimpa. Yang ada di luar layar tidak disentuh.

(async () => { let bersihkan = () => {}; try {
  const NAMA_SECTION = "A. Awal"
  const NAMA_LAMA: string[] = [] // nama section di versi sebelumnya
  const LAYAR_AWAL = "24-1"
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
  // 24 Perkenalan Aplikasi: lima halaman yang digeser
  const AKHIR = 5
  function halaman(nama: string, ke_: number, judul: string, kalimat: string) {
    const f = layar(nama)
    if (ke_ < AKHIR) ke(teks(f, "Lewati", 264, 44, { s: 13, m: true, c: ABU, w: 80, rata: "RIGHT" }), "24-" + AKHIR)
    const g = kotak(f, TEPI_X, 84, ISI, 348, { fill: MUDA, r: 24, nama: "Gambar (geser)" })
    g.clipsContent = true
    ke(g, "24-" + (ke_ < AKHIR ? ke_ + 1 : ke_ - 1)).setPluginData(KUNCI_GERAK, ke_ < AKHIR ? "LEFT" : "RIGHT")
    teks(f, judul, TEPI_X, 464, { s: 24, lh: 32, b: true, w: ISI, rata: "CENTER" })
    teks(f, kalimat, 40, 506, { s: 15, lh: 23, c: ABU, w: 280, rata: "CENTER" })
    // Titik penanda halaman
    for (let i = 1; i <= AKHIR; i++) {
      const x = 136 + (i - 1) * 16 + (i > ke_ ? 16 : 0), kini = i === ke_
      const t = kotak(f, x, 588, kini ? 24 : 8, 8, { fill: kini ? HITAM : TEPI, r: 4, nama: "Titik halaman " + i })
      if (!kini) ke(t, "24-" + i)
    }
    return { f, g }
  }

  // 24-1 Selesaikan yang penting: inti aplikasi, tugas yang dibereskan satu per satu
  const p0 = halaman("24-1 Perkenalan: selesaikan yang penting", 1, "Selesaikan yang penting", "Catat tugasmu, pilih fokus hari ini, lalu bereskan satu per satu.")
  const cincin = figma.createNodeFromSvg(`<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96" fill="none" stroke-width="10" stroke-linecap="round"><circle cx="48" cy="48" r="42" stroke="${SEDANG}"/><path d="M48 6a42 42 0 1 1-36.4 63" stroke="${HITAM}"/></svg>`)
  cincin.name = "Lingkaran progres"
  p0.g.appendChild(cincin)
  cincin.x = 24
  cincin.y = 24
  teks(p0.g, "2/3", 24, 58, { s: 20, lh: 28, b: true, w: 96, rata: "CENTER" })
  teks(p0.g, "Fokus hari ini", 140, 46, { s: 17, lh: 24, b: true })
  teks(p0.g, "Tinggal 1 tugas lagi", 140, 73, { s: 13, lh: 18, c: ABU })
  const inti: [string, boolean][] = [["Kirim laporan", true], ["Bayar tagihan internet", true], ["Tulis latar belakang", false]]
  inti.forEach(([nama, beres], i) => {
    const r = kotak(p0.g, beres ? 28 : 16, 148 + i * 56, beres ? 272 : 296, beres ? 46 : 64, { fill: beres ? PUTIH : HITAM, stroke: beres ? TEPI : undefined, r: 14, nama: "Tugas: " + nama })
    if (beres) kotakCentang(r, 12, 11, true, 24)
    else kotak(r, 18, 18, 28, 28, { stroke: PUTIH, tebal: 2, r: 8, nama: "Centang: belum" })
    teks(r, nama, beres ? 48 : 60, beres ? 13 : 21, { s: beres ? 14 : 16, lh: beres ? 20 : 22, m: beres, b: !beres, c: beres ? ABU : PUTIH, coret: beres })
  })
  tombol(p0.f, "Lanjut", TEPI_X, 736, ISI, true, "24-2")

  // 24-2 Rencanakan minggumu: kartu minggu dengan tugas yang sudah tersusun
  const p1 = halaman("24-2 Perkenalan: rencanakan minggumu", 2, "Rencanakan minggumu", "Bingung mulai dari mana? Kami bantu susun rencananya.")
  kotak(p1.g, 56, 44, 216, 240, { fill: SEDANG, r: 18, nama: "Kartu belakang" })
  const k1 = kotak(p1.g, 36, 64, 256, 236, { fill: PUTIH, stroke: HITAM, tebal: 1.75, r: 18, nama: "Kartu minggu" })
  teks(k1, "Minggu ini", 16, 14, { s: 15, lh: 20, b: true })
  ;["S", "S", "R", "K", "J", "S", "M"].forEach((h, i) => {
    const kini = i === 2
    const d = kotak(k1, 14 + i * 33, 44, 28, 28, { fill: kini ? HITAM : MUDA, r: 14, nama: "Hari " + (i + 1) })
    teks(d, h, 0, 5, { s: 12, lh: 18, b: kini, c: kini ? PUTIH : ABU, w: 28, rata: "CENTER" })
  })
  const rencana: [string, boolean][] = [["Kirim laporan", true], ["Tulis latar belakang", false], ["Belanja bulanan", false]]
  rencana.forEach(([nama, beres], i) => {
    const r = kotak(k1, 14, 88 + i * 46, 228, 38, { fill: beres ? MUDA : PUTIH, stroke: beres ? undefined : TEPI, r: 10, nama: "Tugas: " + nama })
    kotakCentang(r, 10, 9, beres, 20)
    teks(r, nama, 40, 9, { s: 13, lh: 20, m: true, c: beres ? ABU : HITAM, coret: beres })
  })
  tombol(p1.f, "Lanjut", TEPI_X, 736, ISI, true, "24-3")

  // 24-3 Pecah pekerjaan besar: satu project menjadi milestone, lalu tugas
  const p2 = halaman("24-3 Perkenalan: pecah pekerjaan besar", 3, "Pecah pekerjaan besar", "Ubah project besar jadi langkah kecil yang bisa selesai hari ini.")
  const garis = (x: number, y: number, w: number, h: number) => kotak(p2.g, x, y, w, h, { fill: HITAM, nama: "Garis penghubung" })
  garis(163, 98, 2, 26)
  garis(61, 124, 206, 2)
  for (const x of [61, 163, 265]) garis(x, 124, 2, 24)
  garis(61, 192, 2, 26)
  const besar = kotak(p2.g, 74, 34, 180, 64, { fill: HITAM, r: 16, nama: "Project" })
  teks(besar, "Skripsi", 0, 12, { s: 17, lh: 22, b: true, c: PUTIH, w: 180, rata: "CENTER" })
  teks(besar, "Pekerjaan besar", 0, 36, { s: 12, c: SEDANG, w: 180, rata: "CENTER" })
  ;["Bab 1", "Bab 2", "Bab 3"].forEach((nama, i) => {
    const m = kotak(p2.g, 18 + i * 102, 148, 88, 44, { fill: PUTIH, stroke: HITAM, tebal: 1.75, r: 12, nama: "Milestone: " + nama })
    teks(m, nama, 0, 12, { s: 14, lh: 20, b: true, w: 88, rata: "CENTER" })
  })
  const kecil: [string, boolean][] = [["Cari 5 jurnal", true], ["Tulis latar belakang", false]]
  kecil.forEach(([nama, beres], i) => {
    const r = kotak(p2.g, 18, 218 + i * 48, 220, 40, { fill: PUTIH, stroke: TEPI, r: 10, nama: "Tugas: " + nama })
    kotakCentang(r, 10, 10, beres, 20)
    teks(r, nama, 40, 10, { s: 13, lh: 20, m: true, c: beres ? ABU : HITAM, coret: beres })
  })
  const hari = kotak(p2.g, 246, 266, 66, 40, { fill: HITAM, r: 20, nama: "Label hari ini" })
  teks(hari, "Hari ini", 0, 11, { s: 12, lh: 18, b: true, c: PUTIH, w: 66, rata: "CENTER" })
  tombol(p2.f, "Lanjut", TEPI_X, 736, ISI, true, "24-4")

  // 24-4 Naik level: karakter di tengah, hadiah di sekelilingnya
  const p3 = halaman("24-4 Perkenalan: naik level", 4, "Naik level", "Selesaikan tugas dan jaga kebiasaan, karaktermu ikut berkembang.")
  kotak(p3.g, 54, 26, 220, 220, { stroke: TEPI, tebal: 1.5, putus: true, r: 110, nama: "Lingkaran luar" })
  const tokoh = kotak(p3.g, 94, 66, 140, 140, { fill: SEDANG, stroke: HITAM, tebal: 2, r: 70, nama: "Tempat gambar karakter" })
  ikon(tokoh, "orang", 32, 30, 76, HITAM, 1.25)
  const hadiah: [string, string, number, number, number][] = [["centang", "+25 XP", 16, 50, 88], ["api", "5 hari", 230, 84, 82], ["buku", "Latihan", 14, 172, 90]]
  for (const [ik, isi, x, y, w] of hadiah) {
    const h = kotak(p3.g, x, y, w, 34, { fill: PUTIH, stroke: HITAM, tebal: 1.5, r: 17, nama: "Hadiah: " + isi })
    ikon(h, ik, 10, 8, 18, HITAM, 2)
    teks(h, isi, 32, 8, { s: 12, lh: 18, b: true })
  }
  const naik = kotak(p3.g, 104, 190, 120, 34, { fill: HITAM, r: 17, nama: "Level" })
  teks(naik, "Level 4 → 5", 0, 8, { s: 13, lh: 18, b: true, c: PUTIH, w: 120, rata: "CENTER" })
  teks(p3.g, "Novice", 34, 262, { s: 14, lh: 20, b: true })
  teks(p3.g, "380 / 400 XP", 174, 264, { s: 12, c: ABU, w: 120, rata: "RIGHT" })
  const bx = kotak(p3.g, 34, 290, 260, 12, { fill: SEDANG, r: 6, nama: "Batang XP" })
  kotak(bx, 0, 0, 247, 12, { fill: HITAM, r: 6, nama: "XP terisi" })
  tombol(p3.f, "Lanjut", TEPI_X, 736, ISI, true, "24-5")

  // 24-5 Satu akun, di mana saja: web dan HP berisi data yang sama, dan data tiap akun terpisah
  const p4 = halaman("24-5 Perkenalan: satu akun, di mana saja", 5, "Satu akun, di mana saja", "Data tersinkron di Android dan web. Tiap akun punya datanya sendiri.")
  const isiSama = (p: FrameNode, x: number, y: number, w: number) => {
    for (let i = 0; i < 3; i++) {
      kotakCentang(p, x, y + i * 26, i < 2, 16)
      kotak(p, x + 24, y + 5 + i * 26, w - (i === 1 ? 12 : 0), 6, { fill: i < 2 ? SEDANG : HITAM, r: 3, nama: "Tugas " + (i + 1) })
    }
  }
  const web = kotak(p4.g, 18, 30, 196, 146, { fill: PUTIH, stroke: HITAM, tebal: 1.75, r: 12, nama: "Web" })
  for (let i = 0; i < 3; i++) kotak(web, 12 + i * 12, 11, 7, 7, { fill: TEPI, r: 3.5, nama: "Titik jendela" })
  kotak(web, 0, 28, 196, 1.5, { fill: HITAM, nama: "Garis jendela" })
  teks(web, "Web", 16, 38, { s: 13, lh: 18, b: true })
  isiSama(web, 16, 64, 110)
  const hp = kotak(p4.g, 224, 22, 88, 162, { fill: PUTIH, stroke: HITAM, tebal: 1.75, r: 16, nama: "Android" })
  kotak(hp, 32, 9, 24, 4, { fill: TEPI, r: 2, nama: "Speaker" })
  teks(hp, "Android", 12, 24, { s: 13, lh: 18, b: true })
  isiSama(hp, 12, 52, 38)
  const sinkron = kotak(p4.g, 196, 148, 46, 46, { fill: HITAM, stroke: MUDA, tebal: 3, r: 23, nama: "Sinkron" })
  ikon(sinkron, "ulang", 11, 11, 24, PUTIH, 2)
  teks(p4.g, "Data tiap akun terpisah", 18, 204, { s: 13, lh: 18, b: true })
  const akun: [string, string][] = [["Arka", "6 tugas"], ["Bima", "3 tugas"]]
  akun.forEach(([nama, jumlah], i) => {
    const k = kotak(p4.g, 18 + i * 150, 230, 142, 90, { fill: PUTIH, stroke: TEPI, r: 14, nama: "Akun " + nama })
    const m = kotak(k, 12, 12, 34, 34, { fill: SEDANG, r: 17, nama: "Gambar akun" })
    ikon(m, "orang", 8, 8, 18)
    teks(k, nama, 56, 11, { s: 14, lh: 18, b: true })
    teks(k, jumlah, 56, 29, { s: 12, c: ABU })
    ikon(k, "gembok", 11, 59, 16, HITAM, 2)
    teks(k, "Hanya " + nama, 32, 58, { s: 12, lh: 18, m: true })
  })
  tombol(p4.f, "Daftar", TEPI_X, 678, ISI, true, "02")
  tombol(p4.f, "Sudah punya akun? Masuk", TEPI_X, 736, ISI, false, "01")

  function isian(f: FrameNode, y: number, label: string, ik: string, isi: string, aktif = false, contoh = false) {
    teks(f, label, TEPI_X, y, { s: 13, lh: 18, m: true })
    const k = kotak(f, TEPI_X, y + 24, ISI, 50, { stroke: aktif ? HITAM : TEPI, tebal: aktif ? 1.75 : 1.5, r: 12, nama: "Isian " + label })
    ikon(k, ik, 14, 15, 20, ABU)
    const t = teks(k, isi, 46, 15, { s: 14, lh: 20, m: !contoh, c: contoh ? ABU : HITAM })
    if (aktif) kotak(k, 48 + Math.ceil(t.width), 15, 1.5, 20, { fill: HITAM, nama: "Kursor" })
    if (label === "Password") ikon(k, "mata", 292, 14, 22, ABU)
    return y + 88
  }

  // 01 Masuk
  const f1 = layar("01 Masuk")
  const logo = kotak(f1, 148, 80, 64, 64, { fill: HITAM, r: 18, nama: "Tempat logo" })
  ikon(logo, "centang", 14, 14, 36, PUTIH, 2.5)
  teks(f1, "RN Quest Log", TEPI_X, 154, { s: 14, lh: 20, m: true, c: ABU, w: ISI, rata: "CENTER" })
  teks(f1, "Selamat datang kembali", TEPI_X, 192, { s: 24, lh: 32, b: true, w: ISI, rata: "CENTER" })
  teks(f1, "Masuk untuk melanjutkan perjalananmu.", TEPI_X, 228, { s: 14, lh: 20, c: ABU, w: ISI, rata: "CENTER" })
  let y = isian(f1, 280, "Email kampus", "surat", "arka@contoh.ac.id")
  y = isian(f1, y, "Password", "gembok", "••••••••", true)
  tombol(f1, "Masuk", TEPI_X, y + 12, ISI, true, "04-1")
  const info = kotak(f1, TEPI_X, y + 80, ISI, 60, { fill: MUDA, r: 12, nama: "Info internet" })
  ikon(info, "info", 14, 19, 22, ABU)
  teks(info, "Butuh internet hanya saat masuk. Setelah itu, aplikasi bisa dipakai offline.", 48, 12, { s: 12, lh: 18, c: ABU, w: 268 })
  const keDaftar = ke(kotak(f1, TEPI_X, 736, ISI, 40, { nama: "Tautan Daftar" }), "02")
  teks(keDaftar, "Belum punya akun?", 71, 10, { s: 14, lh: 20, c: ABU })
  teks(keDaftar, "Daftar", 209, 10, { s: 14, lh: 20, b: true, garis: true })

  // 02 Daftar: satu gambar untuk isian biasa, satu lagi saat password belum memenuhi syarat
  function daftar(nama: string, gagal: boolean) {
    const f = layar(nama)
    ke(ikon(f, "kembali", TEPI_X - 4, 40, 24), "<")
    teks(f, "Buat karaktermu", TEPI_X, 76, { s: 24, lh: 32, b: true })
    const kartu = kotak(f, TEPI_X, 122, ISI, 88, { fill: MUDA, r: 16, nama: "Pratinjau karakter" })
    const muka = kotak(kartu, 14, 14, 60, 60, { fill: SEDANG, r: 30, nama: "Tempat gambar karakter" })
    ikon(muka, "orang", 14, 14, 32, HITAM, 1.5)
    teks(kartu, "Arka", 90, 14, { s: 17, lh: 22, b: true })
    teks(kartu, "Level 1 · Novice", 90, 37, { s: 12, c: ABU })
    kotak(kartu, 90, 62, 222, 6, { fill: SEDANG, r: 3, nama: "Batang XP (kosong)" })
    let y = isian(f, 226, "Nama karakter", "orang", "Arka")
    y = isian(f, y, "Email kampus", "surat", "arka@contoh.ac.id")
    const yPass = y
    y = gagal ? isian(f, y, "Password", "gembok", "••••••", true) : isian(f, y, "Password", "gembok", "Min. 8 karakter, huruf dan angka", false, true)
    y = isian(f, y, "Konfirmasi password", "gembok", "Ketik ulang password", false, true)
    // Ketuk kolom password untuk mencoba popup, ketuk lagi untuk menutupnya
    ke(kotak(f, TEPI_X, yPass + 24, 280, 50, { nama: "Kolom password (ketuk)" }), gagal ? "02" : "02-2")
    const awas = kotak(f, TEPI_X, y + 2, ISI, 60, { stroke: HITAM, tebal: 1.5, r: 12, nama: "Peringatan password" })
    ikon(awas, "info", 14, 19, 22)
    teks(awas, "Simpan password baik-baik. Password yang lupa belum bisa dipulihkan.", 48, 12, { s: 12, lh: 18, m: true, w: 268 })
    tombol(f, "Daftar", TEPI_X, 678, ISI, true, gagal ? "" : "03")
    const keMasuk = ke(kotak(f, TEPI_X, 736, ISI, 40, { nama: "Tautan Masuk" }), "01")
    teks(keMasuk, "Sudah punya akun?", 71, 10, { s: 14, lh: 20, c: ABU })
    teks(keMasuk, "Masuk", 209, 10, { s: 14, lh: 20, b: true, garis: true })
    if (gagal) {
      const pop = ke(kotak(f, TEPI_X, yPass + 74, ISI, 38, { nama: "Popup syarat password" }), "02")
      const segitiga = figma.createNodeFromSvg(`<svg xmlns="http://www.w3.org/2000/svg" width="16" height="8" viewBox="0 0 16 8"><path d="M8 0L16 8H0z" fill="${HITAM}"/></svg>`)
      segitiga.name = "Panah popup"
      pop.appendChild(segitiga)
      segitiga.x = 44
      segitiga.y = 1
      const badan = kotak(pop, 0, 7, ISI, 31, { fill: HITAM, r: 10, nama: "Isi popup" })
      ikon(badan, "info", 13, 6, 19, PUTIH)
      teks(badan, "Minimal 8 karakter, berisi huruf dan angka.", 42, 6, { s: 12, lh: 19, m: true, c: PUTIH })
    }
  }
  daftar("02 Daftar", false)
  daftar("02-2 Daftar: password belum memenuhi syarat", true)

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
} })()
