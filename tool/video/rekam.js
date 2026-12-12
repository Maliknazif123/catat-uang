const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  const ctx = await b.newContext({ viewport: { width: 412, height: 860 }, deviceScaleFactor: 2,
    recordVideo: { dir: '/tmp/vid/rek', size: { width: 824, height: 1720 } } });
  const p = await ctx.newPage();
  const t0 = Date.now();
  const marks = {};
  const tandai = n => { marks[n] = (Date.now() - t0) / 1000; console.log(n, marks[n]); };
  p.on('pageerror', e => console.log('ERR ' + e.message));
  const tunggu = ms => p.waitForTimeout(ms);
  const tombol = async (nama, opsi = {}) => {
    const l = p.getByRole('button', { name: nama, exact: opsi.exact ?? true });
    await (opsi.akhir ? l.last() : l.first()).click();
  };
  const tab = async n => p.getByRole('tab', { name: new RegExp(n) }).first().click().catch(() => tombol(n, { exact: false }));
  await p.goto('http://localhost:8765/catat-uang/');
  await tunggu(6000);
  await p.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  await tunggu(1500);
  tandai('s2'); // onboarding
  await tunggu(3000); await tombol('Lanjut'); await tunggu(3200);
  await tombol('Lanjut'); await tunggu(3500);
  await tombol('Nanti saja'); await tunggu(1500);
  await tombol('Coba dengan data contoh'); await tunggu(2500);
  tandai('s1'); // beranda
  await tunggu(2500);
  for (let i = 0; i < 6; i++) { await p.mouse.move(200, 500); await p.mouse.wheel(0, 110); await tunggu(300); }
  await tunggu(1500);
  for (let i = 0; i < 6; i++) { await p.mouse.wheel(0, -110); await tunggu(200); }
  await tunggu(1500);
  tandai('s3'); // catat
  await tunggu(1200);
  await tombol('Tambah catatan', { exact: false }); await tunggu(1500);
  await p.keyboard.type('25000', { delay: 250 }); await tunggu(1000);
  await tombol('Makan'); await tunggu(1200);
  await tombol('Simpan'); await tunggu(3500);
  tandai('s4'); // tagihan
  await tab('Tagihan'); await tunggu(3500);
  await tombol('Sudah bayar'); await tunggu(1800);
  await tombol('Sudah bayar', { akhir: true }); await tunggu(4500);
  tandai('s5'); // anggaran
  await tab('Anggaran'); await tunggu(3000);
  for (let i = 0; i < 4; i++) { await p.mouse.move(200, 500); await p.mouse.wheel(0, 100); await tunggu(300); }
  await tunggu(3000);
  tandai('s6'); // rekap
  await tab('Beranda'); await tunggu(800);
  await tombol('Rekap'); await tunggu(5500);
  await tombol('Kembali', { exact: false }).catch(() => p.goBack());
  await tunggu(800);
  tandai('s7'); // tema
  await tab('Lainnya'); await tunggu(2000);
  await tombol('Pink', { exact: false }).catch(e => console.log('pink', e.message)); await tunggu(1500);
  await tab('Beranda'); await tunggu(4500);
  tandai('end');
  require('fs').writeFileSync('/tmp/vid/marks.json', JSON.stringify(marks));
  await ctx.close(); await b.close();
})();
