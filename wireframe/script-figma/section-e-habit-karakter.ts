// Wireframe section E. Habit dan Karakter (5 gambar)
// Cara pakai: di Scripter tekan + (script baru), tempel seluruh isi file ini, lalu tekan Run.
// Kalau section ini sudah ada di halaman yang dibuka, isi setiap layarnya ditimpa di tempat yang sama.
// Perubahan yang kamu buat sendiri DI DALAM layar ikut tertimpa. Yang ada di luar layar tidak disentuh.

(async () => { let bersihkan = () => {}; try {
  const NAMA_SECTION = "E. Habit dan Karakter"
  const NAMA_LAMA: string[] = [] // nama section di versi sebelumnya
  const LAYAR_AWAL = "14"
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

  // Tanda satu hari: tercapai (hitam), kosong, tombol - (streak putus), atau belum diisi (putus-putus)
  type Tanda = "ya" | "kosong" | "minus" | "tanya"
  function tandaHari(p: Induk, x: number, y: number, t: Tanda, kini: boolean) {
    const k = kotak(p, x, y, 13, 13, {
      fill: t === "ya" ? HITAM : PUTIH, stroke: t === "kosong" && !kini ? TEPI : HITAM,
      tebal: kini ? 2 : 1.25, putus: t === "tanya", r: 6.5, nama: "Tanda: " + t,
    })
    if (t === "tanya") k.dashPattern = [2, 2]
    if (t === "minus") ikon(k, "kurang", 1.5, 1.5, 10, HITAM, 3)
  }

  type Habit = { ikon: string, nama: string, ket: string, streak: number, label: string, hari: Tanda[], tombolnya: ["tambah" | "kurang", boolean][], lupa?: boolean }
  function kartuHabit(f: FrameNode, h: Habit) {
    const dua = h.tombolnya.length === 2, tinggi = dua ? 76 : 72, geser = dua ? 2 : 0
    const k = ke(kotak(f, TEPI_X, y, ISI, tinggi, { fill: PUTIH, stroke: TEPI, r: 14, nama: "Habit: " + h.nama }), "16")
    const g = kotak(k, 10, 14 + geser, 44, 44, { fill: MUDA, r: 12, nama: "Ikon habit" })
    ikon(g, h.ikon, 10, 10, 24)
    teks(k, h.nama, 64, 8 + geser, { s: 14, lh: 20, b: true })
    // Tujuh hari terakhir, paling kanan adalah hari ini
    h.hari.forEach((t, i) => tandaHari(k, 64 + i * 16, 32 + geser, t, i === 6))
    teks(k, h.ket, 64, 49 + geser, { s: 11, lh: 16, m: h.lupa, c: h.lupa ? HITAM : ABU, garis: h.lupa })
    const angka = teks(k, String(h.streak), 0, 11 + geser, { s: 22, lh: 28, b: true, c: h.streak ? HITAM : ABU })
    const lebar = 20 + angka.width, kiri = 232 - lebar / 2
    ikon(k, "api", kiri, 15 + geser, 19, h.streak ? HITAM : ABU, 2)
    angka.x = kiri + 20
    teks(k, h.label, 200, 41 + geser, { s: 11, lh: 16, c: ABU, w: 64, rata: "CENTER" })
    // Dua tombol disusun atas bawah: + di atas, - di bawah
    if (dua) h.tombolnya.forEach(([t, aktif], i) => {
      const b = kotak(k, 280, 4 + i * 36, 40, 32, { fill: aktif ? HITAM : PUTIH, stroke: HITAM, tebal: 1.75, r: 10, nama: "Tombol " + (t === "tambah" ? "+" : "-") })
      ikon(b, t, 11, 7, 18, aktif ? PUTIH : HITAM, 2)
    })
    else tombolHabit(k, 282, 18, h.tombolnya[0][0], h.tombolnya[0][1])
    y += tinggi + 6
  }

  function isiHabit(f: FrameNode) {
    teks(f, "Habit", TEPI_X, 34, { s: 24, b: true })

    // Ringkasan hari ini
    const r = kotak(f, TEPI_X, 76, ISI, 66, { fill: MUDA, r: 14, nama: "Ringkasan hari ini" })
    const cincin = figma.createNodeFromSvg(`<svg xmlns="http://www.w3.org/2000/svg" width="50" height="50" viewBox="0 0 50 50" fill="none" stroke-width="6" stroke-linecap="round"><circle cx="25" cy="25" r="21" stroke="${SEDANG}"/><path d="M25 4a21 21 0 0 1 21 21" stroke="${HITAM}"/></svg>`)
    cincin.name = "Lingkaran progres"
    r.appendChild(cincin)
    cincin.x = 12
    cincin.y = 8
    teks(r, "1/4", 12, 24, { s: 13, lh: 18, b: true, w: 50, rata: "CENTER" })
    teks(r, "Hari ini 1 dari 4 habit", 76, 12, { s: 15, lh: 22, b: true })
    teks(r, "Streak terpanjang: Minum obat, 12 hari", 76, 36, { s: 12, c: ABU })

    // Deretan Senin sampai Minggu, sama seperti layar 08. Centang kecil: semua habit hari itu tercapai.
    const strip = kotak(f, 0, 150, LEBAR, 50, { nama: "Deretan tanggal" })
    const w = ISI / 7
    ;["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"].forEach((h, i) => {
      const kini = i === 2, nanti = i > 2
      const k = kotak(strip, TEPI_X + i * w, 0, w, 50, { nama: "Tanggal " + h })
      teks(k, h, 0, 0, { s: 11, lh: 16, b: kini, c: kini ? HITAM : ABU, w, rata: "CENTER" })
      const bulat = kotak(k, (w - 32) / 2, 17, 32, 32, { fill: kini ? HITAM : undefined, r: 16, nama: kini ? "Hari ini" : "Tanggal" })
      teks(bulat, String(21 + i), 0, 6, { s: 15, lh: 20, b: kini, m: true, c: kini ? PUTIH : nanti ? ABU : HITAM, w: 32, rata: "CENTER" })
      if (i === 0) {
        const c = kotak(k, w / 2 + 9, 35, 15, 15, { fill: HITAM, r: 7.5, nama: "Semua habit tercapai" })
        ikon(c, "centang", 2, 2, 11, PUTIH, 3)
      }
    })

    y = judulBagian(f, 206, "Latihan", "Tekan + saat dilakukan") - 2
    kartuHabit(f, { ikon: "buku", nama: "Membaca", ket: "Rekor 9 hari", streak: 4, label: "streak", hari: ["ya", "kosong", "ya", "ya", "ya", "ya", "kosong"], tombolnya: [["tambah", false]] })
    kartuHabit(f, { ikon: "barbel", nama: "Olahraga", ket: "Rekor 3 hari", streak: 0, label: "streak", hari: ["kosong", "ya", "kosong", "kosong", "ya", "kosong", "kosong"], tombolnya: [["tambah", false]] })
    y = judulBagian(f, y, "Ikrar", "Tekan + atau - setiap jadwal") - 2
    kartuHabit(f, { ikon: "pil", nama: "Minum obat", ket: "Rekor 20 hari", streak: 12, label: "streak", hari: ["ya", "ya", "ya", "ya", "ya", "ya", "ya"], tombolnya: [["tambah", true], ["kurang", false]] })
    kartuHabit(f, { ikon: "matahari", nama: "Ibadah pagi", ket: "Isi kemarin", streak: 8, label: "streak", hari: ["ya", "ya", "ya", "ya", "ya", "tanya", "kosong"], tombolnya: [["tambah", false], ["kurang", false]], lupa: true })
    y = judulBagian(f, y, "Godaan", "Tekan - jika terlanjur") - 2
    kartuHabit(f, { ikon: "bulan", nama: "Begadang", ket: "Rekor 11 hari", streak: 3, label: "hari bersih", hari: ["ya", "ya", "minus", "ya", "ya", "ya", "kosong"], tombolnya: [["kurang", false]] })
  }

  // 14 Habit
  const f14 = layar("14 Habit")
  isiHabit(f14)
  tombolTambah(f14, "Tombol tambah habit", "15")
  menuBawah(f14, 2)

  // 14-2 Petunjuk pertama kali: muncul saat tab Habit pertama kali dibuka, jadi latarnya masih kosong
  const f142 = layar("14-2 Petunjuk: tiga jenis habit")
  teks(f142, "Habit", TEPI_X, 34, { s: 24, b: true })
  const kosong = kotak(f142, TEPI_X, 76, ISI, 66, { stroke: TEPI, tebal: 1.5, putus: true, r: 14, nama: "Belum ada habit" })
  teks(kosong, "Belum ada habit", 0, 12, { s: 14, lh: 20, b: true, w: ISI, rata: "CENTER" })
  teks(kosong, "Pilih contoh di bawah atau tekan +.", 0, 34, { s: 12, c: ABU, w: ISI, rata: "CENTER" })
  y = judulBagian(f142, 158, "Contoh untuk memulai")
  for (const [ik, nama, tipe] of [["buku", "Membaca", "Latihan"], ["pil", "Minum obat", "Ikrar"], ["bulan", "Begadang", "Godaan"]]) {
    const k = kotak(f142, TEPI_X, y + 4, ISI, 56, { stroke: TEPI, r: 12, nama: "Contoh " + nama })
    ikon(k, ik, 16, 17, 22)
    teks(k, nama, 54, 8, { s: 14, lh: 20, m: true })
    teks(k, tipe, 54, 29, { s: 12, c: ABU })
    y += 64
  }
  tombolTambah(f142, "Tombol tambah habit", "15")
  menuBawah(f142, 2)
  for (const n of f142.findAll(x => x.getPluginData(KUNCI) !== "")) n.setPluginData(KUNCI, "")
  ke(kotak(f142, 0, 0, LEBAR, TINGGI, { fill: "#000000", opacity: 0.6, nama: "Latar redup (ketuk untuk lewati)" }), "14")
  // Tombol yang dijelaskan tetap terang, dengan cincin di sekelilingnya
  kotak(f142, 282, 660, 70, 70, { fill: PUTIH, r: 22, nama: "Sorotan" })
  const sorot = kotak(f142, 290, 668, 54, 54, { fill: HITAM, r: 16, nama: "Tombol yang disorot" })
  ikon(sorot, "tambah", 14, 14, 26, PUTIH, 2)
  const ptj = kotak(f142, TEPI_X, 318, ISI, 322, { fill: PUTIH, r: 20, nama: "Kotak petunjuk" })
  const panah = figma.createNodeFromSvg(`<svg xmlns="http://www.w3.org/2000/svg" width="28" height="14" viewBox="0 0 28 14"><path d="M0 0h28L14 14z" fill="${PUTIH}"/></svg>`)
  panah.name = "Panah"
  f142.appendChild(panah)
  panah.x = 303
  panah.y = 639
  const lampu = kotak(ptj, 16, 16, 36, 36, { fill: MUDA, r: 18, nama: "Tempat ikon" })
  ikon(lampu, "ide", 8, 8, 20)
  teks(ptj, "Tiga jenis habit", 62, 22, { s: 16, lh: 24, b: true })
  teks(ptj, "Jenisnya menentukan tombol yang kamu tekan.", 16, 62, { s: 13, lh: 19, c: ABU, w: 296 })
  const jenis: [string, string, ("tambah" | "kurang")[]][] = [["Latihan", "Tekan + saat dilakukan", ["tambah"]], ["Ikrar", "+ jika ditepati, - jika tidak", ["tambah", "kurang"]], ["Godaan", "Tekan - saat terlanjur", ["kurang"]]]
  let yj = 92
  jenis.forEach(([nama, ket, tanda]) => {
    const t2 = tanda.length > 1 ? 64 : 46 // Ikrar lebih tinggi karena + dan - disusun atas bawah
    const r = kotak(ptj, 16, yj, 296, t2, { nama: "Jenis " + nama })
    yj += t2
    teks(r, nama, 0, t2 / 2 - 19, { s: 14, lh: 20, b: true })
    teks(r, ket, 0, t2 / 2 + 1, { s: 12, lh: 17, c: ABU })
    tanda.forEach((t, j) => {
      const b = kotak(r, 262, tanda.length > 1 ? 3 + j * 30 : 9, 34, 28, { stroke: HITAM, tebal: 1.5, r: 9, nama: "Tombol " + (t === "tambah" ? "+" : "-") })
      ikon(b, t, 9, 6, 16, HITAM, 2)
    })
  })
  tombol(ptj, "Mengerti", 16, 258, 296, true, "14")

  // 15 Tambah Habit: lembar bawah di atas layar 14
  const f15 = layar("15 Tambah Habit")
  isiHabit(f15)
  // Tombol di latar tidak boleh bisa diketuk
  for (const n of f15.findAll(x => x.getPluginData(KUNCI) !== "")) n.setPluginData(KUNCI, "")
  ke(kotak(f15, 0, 0, LEBAR, TINGGI, { fill: "#000000", opacity: 0.45, nama: "Latar redup (ketuk untuk tutup)" }), "<")
  const l15 = kotak(f15, 0, 64, LEBAR, 760, { fill: PUTIH, r: 20, nama: "Lembar bawah" })
  kotak(l15, 162, 8, 36, 4, { fill: SEDANG, r: 2, nama: "Pegangan" })
  teks(l15, "Tambah Habit", TEPI_X, 24, { s: 18, lh: 26, b: true })
  ke(ikon(l15, "tutup", 320, 25, 24), "<")

  teks(l15, "Ikon dan nama", TEPI_X, 62, { s: 12, c: ABU })
  const ikon15 = kotak(l15, TEPI_X, 82, 46, 46, { fill: MUDA, stroke: TEPI, r: 12, nama: "Pilih ikon" })
  ikon(ikon15, "pil", 11, 11, 24)
  const nama15 = kotak(l15, TEPI_X + 54, 82, ISI - 54, 46, { stroke: HITAM, tebal: 1.75, r: 12, nama: "Isian nama" })
  const ketik = teks(nama15, "Minum vitamin", 14, 13, { s: 14, lh: 20, m: true })
  kotak(nama15, 16 + Math.ceil(ketik.width), 13, 1.5, 20, { fill: HITAM, nama: "Kursor" })

  teks(l15, "Tipe", TEPI_X, 142, { s: 12, c: ABU })
  const tipe: [string, string, ("tambah" | "kurang")[], boolean][] = [
    ["Latihan", "Kebiasaan yang ingin diperbanyak.", ["tambah"], false],
    ["Ikrar", "Janji yang ditepati sesuai jadwal.", ["kurang", "tambah"], true],
    ["Godaan", "Kebiasaan yang ingin dikurangi.", ["kurang"], false],
  ]
  tipe.forEach(([nama, ket, tombolnya, dipilih], i) => {
    const k = kotak(l15, TEPI_X, 162 + i * 64, ISI, 56, { fill: dipilih ? MUDA : PUTIH, stroke: dipilih ? HITAM : TEPI, tebal: dipilih ? 1.75 : 1, r: 12, nama: "Tipe " + nama })
    const bulat = kotak(k, 14, 18, 20, 20, { fill: PUTIH, stroke: dipilih ? HITAM : TEPI, tebal: dipilih ? 6 : 1.5, r: 10, nama: dipilih ? "Dipilih" : "Belum dipilih" })
    bulat.name = dipilih ? "Dipilih" : "Belum dipilih"
    teks(k, nama, 46, 9, { s: 14, lh: 20, b: true })
    teks(k, ket, 46, 30, { s: 12, c: ABU })
    tombolnya.forEach((t, j) => ikon(k, t, ISI - 14 - (tombolnya.length - j) * 24 + 4, 18, 20, HITAM, 2))
  })

  teks(l15, "Kategori", TEPI_X, 364, { s: 12, c: ABU })
  barisPil(l15, ["Kuliah", "Kerja", "Diri", "Hobi"], TEPI_X, 384, 2, 36)
  teks(l15, "Diri masuk ke class Monk.", TEPI_X, 428, { s: 12, c: ABU })

  teks(l15, "Jadwal", TEPI_X, 460, { s: 12, c: ABU })
  barisPil(l15, ["Setiap hari", "Hari tertentu"], TEPI_X, 480, 1, 36)
  ;["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"].forEach((h, i) => {
    const pilih = i === 0 || i === 2 || i === 4
    const d = kotak(l15, TEPI_X + i * 48, 528, 40, 40, { fill: pilih ? HITAM : PUTIH, stroke: pilih ? HITAM : TEPI, r: 20, nama: "Hari " + h })
    teks(d, h, 0, 11, { s: 12, lh: 18, m: true, c: pilih ? PUTIH : HITAM, w: 40, rata: "CENTER" })
  })
  teks(l15, "Hari di luar jadwal tidak memutus streak.", TEPI_X, 578, { s: 12, c: ABU })
  tombol(l15, "Simpan habit", TEPI_X, 672, ISI, true, "14")

  // 17 Karakter
  function isiKarakter(f17: FrameNode) {
  teks(f17, "Karakter", TEPI_X, 38, { s: 24, b: true })
  const kk = kotak(f17, TEPI_X, 76, ISI, 188, { fill: MUDA, r: 12, nama: "Kartu karakter" })
  const gambar = kotak(kk, 128, 12, 72, 72, { fill: SEDANG, r: 36, nama: "Tempat gambar karakter" })
  ikon(gambar, "orang", 16, 16, 40, HITAM, 1.5)
  teks(kk, "Arka", 0, 88, { s: 18, lh: 26, b: true, w: ISI, rata: "CENTER" })
  teks(kk, "Level 4 · Novice", 0, 113, { s: 13, lh: 18, c: ABU, w: ISI, rata: "CENTER" })
  const xp = kotak(kk, 16, 142, 296, 8, { fill: SEDANG, r: 4, nama: "Batang XP" })
  kotak(xp, 0, 0, 296 * 0.3, 8, { fill: HITAM, r: 4, nama: "XP terisi" })
  teks(kk, "120 / 400 XP", 16, 158, { s: 12, m: true })
  teks(kk, "280 XP lagi ke level 5", 132, 158, { s: 12, c: ABU, w: 180, rata: "RIGHT" })

  const angka17: [string, string, boolean][] = [["5 hari", "Api semangat", true], ["12 hari", "Rekor terbaik", false]]
  angka17.forEach(([n, ket, api], i) => {
    const k = kotak(f17, TEPI_X + i * 168, 274, 160, 56, { stroke: TEPI, r: 12, nama: ket })
    if (api) ikon(k, "api", 12, 15, 26)
    teks(k, n, api ? 48 : 14, 7, { s: 16, lh: 22, b: true })
    teks(k, ket, api ? 48 : 14, 31, { s: 12, c: ABU })
  })

  y = judulBagian(f17, 342, "Daily Quest hari ini", "2 dari 3")
  const dq = ke(kotak(f17, TEPI_X, y, ISI, 56, { stroke: TEPI, r: 12, nama: "Daily Quest" }), "04-1")
  for (let i = 0; i < 3; i++) kotak(dq, 14 + i * 102, 14, 96, 8, { fill: i < 2 ? HITAM : SEDANG, r: 4, nama: "Tugas " + (i + 1) })
  teks(dq, "1 tugas lagi untuk bonus XP dan Api semangat.", 14, 31, { s: 12, c: ABU })

  y = judulBagian(f17, 434, "Pengaturan")
  const menu17: [string, string, string, string][] = [
    ["pedang", "Pilih Class", "Terbuka di level 5", "18"],
    ["map", "Kategori", "4 kategori", "19"],
    ["matahari", "Tampilan", "Ikuti perangkat", "17-2"],
    ["ide", "Petunjuk", "Ulangi", "14-2"],
    ["ulang", "Akun dan Sinkronisasi", "Semua tersimpan", "20"],
  ]
  for (const [ik, nama, ket, tujuan] of menu17) {
    const r = ke(baris(f17, y, 41, "Menu " + nama), tujuan)
    ikon(r, ik, 0, 10, 20)
    teks(r, nama, 30, 10, { s: 14, lh: 20, m: true })
    teks(r, ket, 190, 11, { s: 12, c: ABU, w: 114, rata: "RIGHT" })
    ikon(r, "lanjut", 310, 12, 16, ABU)
    y += 41
  }
  tombolTambah(f17)
  menuBawah(f17, 3)
  }
  isiKarakter(layar("17 Karakter"))

  // 17-2 Tampilan: lembar bawah dengan tiga pilihan tema
  const f172 = layar("17-2 Tampilan: pilih tema")
  isiKarakter(f172)
  for (const n of f172.findAll(x => x.getPluginData(KUNCI) !== "")) n.setPluginData(KUNCI, "")
  ke(kotak(f172, 0, 0, LEBAR, TINGGI, { fill: "#000000", opacity: 0.45, nama: "Latar redup (ketuk untuk tutup)" }), "17")
  const l172 = kotak(f172, 0, 456, LEBAR, 368, { fill: PUTIH, r: 20, nama: "Lembar bawah" })
  kotak(l172, 162, 8, 36, 4, { fill: SEDANG, r: 2, nama: "Pegangan" })
  teks(l172, "Tampilan", TEPI_X, 24, { s: 18, lh: 26, b: true })
  ke(ikon(l172, "tutup", 320, 25, 24), "17")
  // Gambar HP kecil: terang, gelap, atau terbagi dua untuk Ikuti perangkat
  function hpKecil(p: FrameNode, x: number, y: number, kiriGelap: boolean, kananGelap: boolean) {
    const h = kotak(p, x, y, 64, 104, { fill: kiriGelap ? "#3A3A3A" : PUTIH, r: 10, nama: "Contoh tampilan" })
    h.clipsContent = true
    if (kiriGelap !== kananGelap) kotak(h, 32, 0, 32, 104, { fill: kananGelap ? "#3A3A3A" : PUTIH, nama: "Separuh" })
    const isi = (x: number, y: number, w: number, t: number, terang: string, gelap: string, nama: string) => {
      const kiri = Math.max(0, Math.min(x + w, 32) - x)
      if (kiri) kotak(h, x, y, kiri, t, { fill: kiriGelap ? gelap : terang, nama })
      if (w - kiri > 0) kotak(h, x + kiri, y, w - kiri, t, { fill: kananGelap ? gelap : terang, nama })
    }
    isi(8, 12, 30, 6, HITAM, PUTIH, "Judul")
    isi(8, 24, 48, 18, SEDANG, "#6B6B6B", "Kartu")
    for (let i = 0; i < 3; i++) isi(8, 50 + i * 11, 48, 5, SEDANG, "#6B6B6B", "Baris")
    isi(0, 88, 64, 16, MUDA, "#555555", "Menu bawah")
    kotak(h, 0, 0, 64, 104, { stroke: HITAM, tebal: 1.75, r: 10, nama: "Tepi HP" })
  }
  const tema: [string, boolean, boolean][] = [["Ikuti perangkat", false, true], ["Terang", false, false], ["Gelap", true, true]]
  tema.forEach(([nama, kiri, kanan], i) => {
    const pilih = i === 0
    const k = kotak(l172, TEPI_X + i * 112, 66, 104, 188, { fill: pilih ? MUDA : PUTIH, stroke: pilih ? HITAM : TEPI, tebal: pilih ? 2 : 1.5, r: 16, nama: "Tema " + nama })
    hpKecil(k, 20, 14, kiri, kanan)
    teks(k, nama, 0, 126, { s: 12, lh: 18, b: pilih, m: true, w: 104, rata: "CENTER" })
    const b = kotak(k, 42, 154, 20, 20, { fill: pilih ? HITAM : PUTIH, stroke: pilih ? HITAM : TEPI, tebal: 1.5, r: 10, nama: pilih ? "Dipilih" : "Belum dipilih" })
    if (pilih) ikon(b, "centang", 3, 3, 14, PUTIH, 3)
  })
  teks(l172, "Langsung berubah saat diketuk.\nHanya berlaku di perangkat ini.", TEPI_X, 270, { s: 12, lh: 18, c: ABU, w: ISI, rata: "CENTER" })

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
