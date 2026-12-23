// Wireframe section C. Minggu (8 gambar)
// Cara pakai: di Scripter tekan + (script baru), tempel seluruh isi file ini, lalu tekan Run.
// Kalau section ini sudah ada di halaman yang dibuka, isi setiap layarnya ditimpa di tempat yang sama.
// Perubahan yang kamu buat sendiri DI DALAM layar ikut tertimpa. Yang ada di luar layar tidak disentuh.

(async () => { let bersihkan = () => {}; try {
  const NAMA_SECTION = "C. Minggu"
  const NAMA_LAMA: string[] = [] // nama section di versi sebelumnya
  const LAYAR_AWAL = "08"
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

  // Kartu tugas dengan tiga pilihan nasib
  function kartuNasib(f: FrameNode, y: number, nama: string, ket: string, pilihan: string[], pilih: number) {
    const k = kotak(f, TEPI_X, y + 4, ISI, 98, { stroke: TEPI, r: 12, nama: "Sisa: " + nama })
    teks(k, nama, 12, 10, { s: 14, m: true })
    teks(k, ket, 12, 30, { s: 12, c: ABU })
    barisPil(k, pilihan, 12, 54, pilih)
    return y + 110
  }

  function duaTombol(f: FrameNode, kiri: string, keKiri: string, kanan: string, keKanan: string) {
    tombol(f, kiri, TEPI_X, 736, 104, false, keKiri)
    tombol(f, kanan, 130, 736, 214, true, keKanan)
  }

  function tombolKecil(f: FrameNode, label: string, x: number, y: number, utama: boolean, tujuan: string) {
    const k = kotak(f, x, y, 160, 40, { fill: utama ? HITAM : PUTIH, stroke: HITAM, tebal: 1.75, r: 10, nama: "Tombol " + label })
    teks(k, label, 0, 11, { s: 13, lh: 18, b: true, c: utama ? PUTIH : HITAM, w: 160, rata: "CENTER" })
    ke(k, tujuan)
  }

  // 08 Minggu: satu gambar untuk minggu ini, satu lagi setelah deretan tanggal digeser
  type Hari = [string, string, string, string, "lewat" | "kini" | "nanti"]
  function kepalaMinggu(f: FrameNode, bulan: string, kanan: string, hari: Hari[], digeserKe: string, arah: string) {
    teks(f, "Weekly", TEPI_X, 38, { s: 24, b: true })
    const paket = ke(pil(f, "Paket Persiapan", 0, 40), "06-2")
    paket.x = LEBAR - TEPI_X - paket.width
    const seg = kotak(f, TEPI_X, 82, ISI, 38, { fill: MUDA, r: 10, nama: "Pilihan Minggu | Questline" })
    const segA = kotak(seg, 3, 3, 160, 32, { fill: HITAM, r: 8, nama: "Minggu (aktif)" })
    teks(segA, "Minggu", 0, 7, { s: 13, lh: 18, b: true, c: PUTIH, w: 160, rata: "CENTER" })
    const segB = ke(kotak(seg, 165, 3, 160, 32, { r: 8, nama: "Questline" }), "11")
    teks(segB, "Questline", 0, 7, { s: 13, lh: 18, m: true, c: ABU, w: 160, rata: "CENTER" })

    teks(f, bulan, TEPI_X, 132, { s: 14, lh: 20, b: true })
    const t = teks(f, kanan, 194, 134, { s: 12, lh: 17, c: ABU, w: 150, rata: "RIGHT", garis: digeserKe === "08" })
    if (digeserKe === "08") ke(t, "08")

    // Deretan hari dan tanggal: digeser ke kiri atau kanan untuk pindah minggu
    const strip = kotak(f, 0, 156, LEBAR, 58, { fill: WARNA_LAYAR, nama: "Deretan tanggal (geser)" })
    const w = ISI / 7
    hari.forEach(([h, tgl, , , waktu], i) => {
      const k = kotak(strip, TEPI_X + i * w, 0, w, 58, { nama: "Tanggal " + h + " " + tgl })
      const kini = waktu === "kini"
      teks(k, h, 0, 2, { s: 11, lh: 16, b: kini, c: kini ? HITAM : ABU, w, rata: "CENTER" })
      const bulat = kotak(k, (w - 34) / 2, 20, 34, 34, { fill: kini ? HITAM : undefined, r: 17, nama: kini ? "Hari ini" : "Tanggal" })
      teks(bulat, tgl, 0, 7, { s: 15, lh: 20, b: kini, m: true, c: kini ? PUTIH : HITAM, w: 34, rata: "CENTER" })
    })
    ke(strip, digeserKe).setPluginData(KUNCI_GERAK, arah)
  }

  function daftarHari(f: FrameNode, y: number, hari: Hari[]) {
    for (const [h, tgl, isi, jumlah, waktu] of hari) {
      const kini = waktu === "kini", lewat = waktu === "lewat", redup = lewat || jumlah === "0"
      const r = kotak(f, TEPI_X, y, ISI, 36, { fill: kini ? MUDA : undefined, r: kini ? 8 : 0, nama: "Hari: " + h })
      if (!kini) kotak(r, 0, 35, ISI, 1, { fill: GARIS, nama: "Garis" })
      teks(r, h, 8, 9, { s: 13, lh: 18, b: true, c: redup ? ABU : HITAM })
      teks(r, tgl, 42, 9, { s: 13, lh: 18, c: ABU })
      teks(r, isi, 72, 9, { s: 13, lh: 18, c: redup ? ABU : HITAM, m: kini })
      if (lewat) ikon(r, "centang", 304, 10, 16, ABU, 2)
      else teks(r, jumlah, 296, 9, { s: 13, lh: 18, c: ABU, w: 24, rata: "RIGHT" })
      if (kini) ke(r, "04-1")
      y += 36
    }
    return y
  }

  function belumDijadwalkan(f: FrameNode, y: number) {
    y = judulBagian(f, y + 12, "Belum dijadwalkan (2)")
    for (const p of barisPil(f, ["Servis laptop", "Baca buku"], TEPI_X, y + 2)) ke(p, "22")
  }

  // 08 Minggu: minggu ini
  const f8 = layar("08 Minggu")
  const hariIni: Hari[] = [
    ["Sen", "21", "3 selesai", "", "lewat"],
    ["Sel", "22", "2 selesai, 1 dipindah", "", "lewat"],
    ["Rab", "23", "Tulis latar belakang, dan 5 lainnya", "6", "kini"],
    ["Kam", "24", "Rapat tim, Revisi bab 1", "2", "nanti"],
    ["Jum", "25", "Kumpul bab 1", "1", "nanti"],
    ["Sab", "26", "Cuci motor", "1", "nanti"],
    ["Min", "27", "Belanja bulanan", "1", "nanti"],
  ]
  kepalaMinggu(f8, "Desember 2026", "Minggu ini", hariIni, "08-2", "LEFT")
  y = judulBagian(f8, 222, "Fokus minggu ini", "1 dari 3 beres")
  const fokus8: [string, string, boolean][] = [["Kumpul bab 1", "3 dari 5 tugas", false], ["Laporan mingguan", "Hari ini", false], ["Beres-beres kos", "Selesai", true]]
  for (const [nama, ket, beres] of fokus8) {
    const r = kotak(f8, TEPI_X, y, ISI, 28, { nama: "Fokus: " + nama })
    kotakCentang(r, 0, 5, beres, 18)
    teks(r, nama, 28, 4, { s: 14, m: !beres, c: beres ? ABU : HITAM, coret: beres })
    teks(r, ket, 178, 6, { s: 12, c: ABU, w: 150, rata: "RIGHT" })
    y += 28
  }
  tombolKecil(f8, "Rencanakan Minggu", TEPI_X, y + 8, true, "09-1")
  tombolKecil(f8, "Review Minggu", 184, y + 8, false, "10-1")
  belumDijadwalkan(f8, daftarHari(f8, y + 56, hariIni))
  tombolTambah(f8)
  menuBawah(f8, 1)

  // 08-2 Minggu: setelah digeser ke minggu depan
  const f82 = layar("08-2 Minggu: digeser ke minggu depan")
  const kosong = "Belum ada tugas"
  const hariDepan: Hari[] = [
    ["Sen", "28", kosong, "0", "nanti"],
    ["Sel", "29", "Siapkan slide presentasi", "1", "nanti"],
    ["Rab", "30", "Presentasi klien", "1", "nanti"],
    ["Kam", "31", kosong, "0", "nanti"],
    ["Jum", "1", kosong, "0", "nanti"],
    ["Sab", "2", kosong, "0", "nanti"],
    ["Min", "3", kosong, "0", "nanti"],
  ]
  kepalaMinggu(f82, "Des 2026 – Jan 2027", "Ke minggu ini", hariDepan, "08", "RIGHT")
  y = judulBagian(f82, 222, "Fokus minggu depan", "Belum dipilih")
  const ajakan = kotak(f82, TEPI_X, y + 4, ISI, 76, { stroke: ABU, tebal: 1.5, putus: true, r: 12, nama: "Fokus kosong" })
  teks(ajakan, "Belum direncanakan", 0, 18, { s: 14, lh: 20, m: true, w: ISI, rata: "CENTER" })
  teks(ajakan, "Pilih 1 sampai 3 fokus dulu.", 0, 40, { s: 12, c: ABU, w: ISI, rata: "CENTER" })
  y += 84
  const rencanakan = ke(kotak(f82, TEPI_X, y + 8, ISI, 40, { fill: HITAM, r: 10, nama: "Tombol Rencanakan Minggu" }), "09-1")
  teks(rencanakan, "Rencanakan Minggu", 0, 11, { s: 13, lh: 18, b: true, c: PUTIH, w: ISI, rata: "CENTER" })
  belumDijadwalkan(f82, daftarHari(f82, y + 56, hariDepan))
  tombolTambah(f82)
  menuBawah(f82, 1)

  // 09-1 Rencanakan Minggu: sisa minggu lalu
  const f91 = layar("09-1 Rencanakan Minggu: sisa minggu lalu")
  y = kepalaPanduan(f91, "Rencanakan Minggu", 1, 3, "Bereskan sisa minggu lalu", "Putuskan satu per satu, supaya minggu ini mulai bersih.", "08")
  y = judulBagian(f91, y, "Belum selesai", "3")
  const nasib9 = ["Minggu ini", "Simpan dulu", "Hapus"]
  y = kartuNasib(f91, y, "Cuci motor", "Diri · sudah 2 kali dipindah", nasib9, 0)
  y = kartuNasib(f91, y, "Belanja bulanan", "Diri · tanpa tenggat", nasib9, 0)
  y = kartuNasib(f91, y, "Rapikan file kuliah", "Kuliah · tanpa tenggat", nasib9, 1)
  teks(f91, "Simpan dulu: pindah ke Belum dijadwalkan.", TEPI_X, y + 6, { s: 12, c: ABU })
  tombol(f91, "Lanjut", TEPI_X, 736, ISI, true, "09-2")

  // 09-2 Rencanakan Minggu: pilih fokus
  const f92 = layar("09-2 Rencanakan Minggu: pilih fokus")
  y = kepalaPanduan(f92, "Rencanakan Minggu", 2, 3, "Apa yang harus beres?", "Pilih 1 sampai 3 fokus. Boleh tugas, boleh questline.", "08")
  function calonFokus(y: number, nama: string, ket: string, no: number) {
    const r = kotak(f92, TEPI_X, y + 4, ISI, 52, { fill: no ? MUDA : PUTIH, stroke: no ? HITAM : GARIS, tebal: no ? 1.5 : 1, r: 12, nama: "Calon fokus: " + nama })
    teks(r, nama, 12, 7, { s: 14, m: true })
    teks(r, ket, 12, 27, { s: 12, c: ABU })
    const n = kotak(r, 290, 13, 26, 26, { fill: no ? HITAM : PUTIH, stroke: no ? HITAM : TEPI, tebal: 1.5, r: 13, nama: "Nomor fokus" })
    if (no) teks(n, String(no), 0, 4, { s: 13, lh: 18, b: true, c: PUTIH, w: 26, rata: "CENTER" })
    return y + 58
  }
  y = judulBagian(f92, y, "Questline", "3 dari 3 dipilih")
  y = calonFokus(y, "Skripsi: Bab 2", "0 dari 6 tugas · tenggat 15 Jan", 1)
  y = judulBagian(f92, y + 14, "Tugas")
  y = calonFokus(y, "Presentasi klien", "Kerja · tenggat Rab, 30 Des", 2)
  y = calonFokus(y, "Belanja bulanan", "Diri · dari minggu lalu", 3)
  y = calonFokus(y, "Cuci motor", "Diri · dari minggu lalu", 0)
  y = calonFokus(y, "Servis laptop", "Diri · belum dijadwalkan", 0)
  const baru = ke(kotak(f92, TEPI_X, y + 12, ISI, 44, { stroke: ABU, tebal: 1.5, putus: true, r: 12, nama: "Tulis tugas baru" }), "21")
  ikon(baru, "tambah", 100, 13, 18)
  teks(baru, "Tulis tugas baru", 124, 12, { s: 14, lh: 20, m: true })
  duaTombol(f92, "Kembali", "09-1", "Lanjut", "09-3")

  // 09-3 Rencanakan Minggu: sebar ke hari
  const f93 = layar("09-3 Rencanakan Minggu: sebar ke hari")
  y = kepalaPanduan(f93, "Rencanakan Minggu", 3, 3, "Kapan mau dikerjakan?", "Pilih tugas, lalu ketuk harinya.", "08")
  y = judulBagian(f93, y, "Belum dijadwalkan", "2")
  barisPil(f93, ["Belanja bulanan", "Servis laptop"], TEPI_X, y + 2, 0)
  y = judulBagian(f93, y + 50, "Minggu ini", "28 Des – 3 Jan")
  const hari9: [string, string, string[], boolean][] = [
    ["Sen", "28", ["Susun kerangka bab 2"], false],
    ["Sel", "29", ["Cari jurnal metode", "Siapkan slide presentasi"], false],
    ["Rab", "30", ["Presentasi klien"], false],
    ["Kam", "31", [], false],
    ["Jum", "1", [], false],
    ["Sab", "2", ["Cuci motor"], true],
    ["Min", "3", [], false],
  ]
  for (const [h, tgl, isi, sasaran] of hari9) {
    const n = isi.length + (sasaran ? 1 : 0)
    const t = Math.max(1, n) * 36 + 10
    const r = kotak(f93, TEPI_X, y, ISI, t, { fill: sasaran ? MUDA : undefined, r: sasaran ? 10 : 0, nama: "Hari: " + h })
    if (!sasaran) kotak(r, 0, t - 1, ISI, 1, { fill: GARIS, nama: "Garis" })
    teks(r, h, 8, 6, { s: 12, b: true })
    teks(r, tgl, 8, 22, { s: 12, c: ABU })
    isi.forEach((nama, i) => {
      const k = kotak(r, 48, 7 + i * 36, 240, 32, { fill: PUTIH, stroke: TEPI, r: 8, nama: "Tugas: " + nama })
      teks(k, nama, 10, 7, { s: 13, lh: 18 })
    })
    if (sasaran) {
      const k = kotak(r, 48, 7 + isi.length * 36, 240, 32, { stroke: ABU, tebal: 1.5, putus: true, r: 8, nama: "Tempat menaruh tugas" })
      teks(k, "Taruh di sini", 10, 7, { s: 13, lh: 18, c: ABU })
    }
    teks(r, String(isi.length), 296, 14, { s: 12, c: ABU, w: 24, rata: "RIGHT" })
    y += t
  }
  duaTombol(f93, "Kembali", "09-2", "Simpan rencana", "08")

  // 10-1 Review Minggu: yang selesai
  const f101 = layar("10-1 Review Minggu: yang selesai")
  y = kepalaPanduan(f101, "Review Minggu", 1, 3, "Ini yang sudah kamu bereskan", "Minggu 21 – 27 Desember. Kerja bagus!", "08")
  const angka: [string, string][] = [["14", "tugas selesai"], ["320", "XP didapat"], ["4", "Daily Quest"]]
  angka.forEach(([n, ket], i) => {
    const k = kotak(f101, TEPI_X + i * 112, y + 2, 104, 76, { fill: MUDA, r: 12, nama: "Angka: " + ket })
    teks(k, n, 0, 12, { s: 24, lh: 30, b: true, w: 104, rata: "CENTER" })
    teks(k, ket, 0, 46, { s: 12, c: ABU, w: 104, rata: "CENTER" })
  })
  function selesai(y: number, nama: string, ket: string) {
    const r = baris(f101, y, 40, "Selesai: " + nama)
    ikon(r, "centang", 0, 10, 20, HITAM, 2)
    teks(r, nama, 30, 10, { s: 14, m: true })
    teks(r, ket, 208, 11, { s: 12, c: ABU, w: 120, rata: "RIGHT" })
    return y + 40
  }
  y = judulBagian(f101, y + 98, "Fokus minggu ini", "3 dari 3 beres")
  y = selesai(y, "Kumpul bab 1", "Skripsi")
  y = selesai(y, "Laporan mingguan", "Kerja")
  y = selesai(y, "Beres-beres kos", "Diri")
  y = judulBagian(f101, y + 16, "Tugas lain", "11")
  y = selesai(y, "Rapat tim", "Kam · +25 XP")
  y = selesai(y, "Pesan tiket kereta", "Rab · +10 XP")
  y = selesai(y, "Balas email dosen", "Rab · +10 XP")
  const lagi = kotak(f101, TEPI_X, y + 8, ISI, 28, { nama: "Lihat 8 lainnya" })
  teks(lagi, "Lihat 8 lainnya", 0, 5, { s: 13, lh: 18, m: true, w: ISI, rata: "CENTER", garis: true })
  tombol(f101, "Lanjut", TEPI_X, 736, ISI, true, "10-2")

  // 10-2 Review Minggu: yang tertunda
  const f102 = layar("10-2 Review Minggu: yang tertunda")
  y = kepalaPanduan(f102, "Review Minggu", 2, 3, "Mau diapakan yang tertunda?", "Pilih yang masih penting, lepaskan sisanya.", "08")
  y = judulBagian(f102, y, "Belum selesai", "3")
  const nasib10 = ["Minggu depan", "Simpan dulu", "Hapus"]
  y = kartuNasib(f102, y, "Cuci motor", "Diri · sudah 2 kali dipindah", nasib10, 0)
  y = kartuNasib(f102, y, "Belanja bulanan", "Diri · tanpa tenggat", nasib10, 0)
  y = kartuNasib(f102, y, "Rapikan file kuliah", "Kuliah · tanpa tenggat", nasib10, 1)
  teks(f102, "Simpan dulu: pindah ke Belum dijadwalkan.", TEPI_X, y + 6, { s: 12, c: ABU })
  duaTombol(f102, "Kembali", "10-1", "Lanjut", "10-3")

  // 10-3 Review Minggu: rekap habit
  const f103 = layar("10-3 Review Minggu: rekap habit")
  y = kepalaPanduan(f103, "Review Minggu", 3, 3, "Bagaimana habitmu?", "Rekap tujuh hari terakhir.", "08")
  const rekap: [string, [string, string][]][] = [
    ["Latihan", [["Membaca", "5 kali"], ["Olahraga", "2 kali"]]],
    ["Ikrar", [["Minum obat", "7 dari 7 hari"], ["Ibadah pagi", "6 dari 7 hari"]]],
    ["Godaan", [["Begadang", "1 kali"]]],
  ]
  for (const [tipe, isi] of rekap) {
    y = judulBagian(f103, y, tipe)
    for (const [nama, hasil] of isi) {
      const r = baris(f103, y, 40, "Rekap: " + nama)
      teks(r, nama, 0, 10, { s: 14, m: true })
      teks(r, hasil, 178, 10, { s: 14, c: ABU, w: 150, rata: "RIGHT" })
      y += 40
    }
    y += 14
  }
  const bonus = kotak(f103, TEPI_X, y + 10, ISI, 84, { fill: MUDA, r: 12, nama: "Bonus review" })
  const lencana = kotak(bonus, 14, 18, 48, 48, { fill: HITAM, r: 24, nama: "Lencana" })
  ikon(lencana, "centang", 12, 12, 24, PUTIH, 2.5)
  teks(bonus, "Review selesai", 76, 20, { s: 14, b: true })
  teks(bonus, "Bonus +50 XP", 76, 42, { s: 14, c: ABU })
  duaTombol(f103, "Selesai", "08", "Rencanakan minggu depan", "09-2")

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
