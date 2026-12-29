// Tes firestore.rules. Jalankan dari folder ini:
//   npm install
//   npm test
// Butuh Java dan koneksi internet (emulator Firestore diunduh sekali).
const { readFileSync } = require('node:fs');
const path = require('node:path');
const { test, before, after, beforeEach } = require('node:test');
const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require('@firebase/rules-unit-testing');

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-sipena',
    firestore: {
      rules: readFileSync(path.join(__dirname, '..', 'firestore.rules'), 'utf8'),
    },
  });
});

after(async () => {
  await env.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await db.doc('users/admin1').set({ role: 'admin', name: 'Admin' });
    await db.doc('users/teacher1').set({ role: 'teacher', name: 'Guru' });
    await db.doc('users/parentA').set({
      role: 'parent',
      name: 'Wali A',
      studentBookNo: '26-A01',
      activationCode: 'TC-AAAAAA',
    });
    // Buku 26-A01 sudah punya wali (parentA); 26-A02 belum.
    await db.doc('students/26-A01').set({
      bookNo: '26-A01',
      name: 'Anak A',
      isParentActive: true,
      parentUid: 'parentA',
      balance: 50000,
      totalDeposits: 85000,
      totalWithdrawals: 35000,
    });
    await db.doc('students/26-A02').set({
      bookNo: '26-A02',
      name: 'Anak B',
      isParentActive: false,
      balance: 10000,
      totalDeposits: 10000,
      totalWithdrawals: 0,
    });
    await db.doc('activation_codes/26-A01').set({
      activationCode: 'TC-AAAAAA',
      isUsed: true,
    });
    await db.doc('activation_codes/26-A02').set({
      activationCode: 'TC-BBBBBB',
      isUsed: false,
    });
    await db.doc('mutations/m1').set({
      studentBookNo: '26-A01',
      amount: 20000,
      isCredit: true,
    });
    await db.doc('mutations/m2').set({
      studentBookNo: '26-A02',
      amount: 10000,
      isCredit: true,
    });
  });
});

const as = (uid) => env.authenticatedContext(uid).firestore();

// Mencoba registrasi wali untuk buku tertentu, persis seperti yang dikirim aplikasi.
function registrationBatch(db, uid, bookNo, code, { role = 'parent' } = {}) {
  const batch = db.batch();
  batch.set(db.doc(`users/${uid}`), {
    name: `Wali Murid (${bookNo})`,
    roleLabel: `Wali Murid · ${bookNo}`,
    role,
    phone: '0812',
    statusLabel: 'Aktif · Android Wali',
    isPending: false,
    studentBookNo: bookNo,
    email: 'wali@example.com',
    activationCode: code,
  });
  batch.update(db.doc(`students/${bookNo}`), {
    isParentActive: true,
    phone: '0812',
    parentUid: uid,
    parentEmail: 'wali@example.com',
  });
  batch.update(db.doc(`activation_codes/${bookNo}`), { isUsed: true });
  return batch;
}

test('tanpa login tidak bisa membaca data apa pun', async () => {
  const db = env.unauthenticatedContext().firestore();
  await assertFails(db.doc('students/26-A01').get());
  await assertFails(db.doc('settings/school').get());
});

test('akun tanpa profil tidak mendapat akses', async () => {
  const db = as('stranger');
  await assertFails(db.doc('students/26-A01').get());
  await assertFails(db.collection('announcements').get());
});

test('admin menerbitkan siswa dan kode aktivasi', async () => {
  const db = as('admin1');
  const batch = db.batch();
  batch.set(db.doc('students/26-A03'), { bookNo: '26-A03', balance: 0 });
  batch.set(db.doc('activation_codes/26-A03'), {
    activationCode: 'TC-CCCCCC',
    isUsed: false,
  });
  await assertSucceeds(batch.commit());
  await assertSucceeds(db.doc('activation_codes/26-A03').get());
});

test('guru tidak bisa membuat siswa atau membaca kode aktivasi', async () => {
  const db = as('teacher1');
  await assertFails(db.doc('students/26-A09').set({ bookNo: '26-A09' }));
  await assertFails(db.doc('activation_codes/26-A02').get());
});

test('guru boleh menyetor dengan selisih saldo yang konsisten', async () => {
  const db = as('teacher1');
  await assertSucceeds(
    db.doc('students/26-A02').update({ balance: 15000, totalDeposits: 15000 }),
  );
});

test('guru boleh menarik selama saldo cukup dan konsisten', async () => {
  const db = as('teacher1');
  await assertSucceeds(
    db.doc('students/26-A02').update({ balance: 4000, totalWithdrawals: 6000 }),
  );
});

test('guru tidak bisa mengubah saldo sembarangan', async () => {
  const db = as('teacher1');
  // Saldo naik tanpa setoran tercatat.
  await assertFails(db.doc('students/26-A02').update({ balance: 999999 }));
  // Total setoran diturunkan.
  await assertFails(
    db.doc('students/26-A02').update({ balance: 0, totalDeposits: 0 }),
  );
  // Saldo negatif.
  await assertFails(
    db.doc('students/26-A02').update({ balance: -1, totalWithdrawals: 10001 }),
  );
  // Mengubah data selain saldo.
  await assertFails(db.doc('students/26-A02').update({ name: 'Diganti' }));
  await assertFails(
    db.doc('students/26-A02').update({ parentUid: 'teacher1' }),
  );
});

test('wali membaca dokumen anaknya saja', async () => {
  const db = as('parentA');
  await assertSucceeds(db.doc('students/26-A01').get());
  await assertFails(db.doc('students/26-A02').get());
  await assertFails(db.collection('students').get());
});

test('wali membaca mutasi anaknya lewat query, bukan milik anak lain', async () => {
  const db = as('parentA');
  await assertSucceeds(
    db.collection('mutations').where('studentBookNo', '==', '26-A01').get(),
  );
  await assertFails(
    db.collection('mutations').where('studentBookNo', '==', '26-A02').get(),
  );
  await assertFails(db.collection('mutations').get());
});

test('wali tidak bisa membaca kode aktivasi maupun daftar pengguna', async () => {
  const db = as('parentA');
  await assertFails(db.doc('activation_codes/26-A02').get());
  await assertFails(db.collection('users').get());
  await assertSucceeds(db.doc('users/parentA').get());
});

test('wali tidak bisa mengubah saldo anaknya atau menulis mutasi', async () => {
  const db = as('parentA');
  await assertFails(db.doc('students/26-A01').update({ balance: 9999999 }));
  await assertFails(
    db.doc('mutations/x').set({
      studentBookNo: '26-A01',
      amount: 1000,
      isCredit: true,
    }),
  );
});

test('wali menulis catatan hanya untuk anaknya', async () => {
  const db = as('parentA');
  await assertSucceeds(
    db.collection('notes').add({ studentBookNo: '26-A01', body: 'Halo' }),
  );
  await assertFails(
    db.collection('notes').add({ studentBookNo: '26-A02', body: 'Halo' }),
  );
});

test('wali hanya boleh menandai catatan anaknya sudah dibaca', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await db.doc('notes/n1').set({ studentBookNo: '26-A01', body: 'Halo', isUnread: true });
    await db.doc('notes/n2').set({ studentBookNo: '26-A02', body: 'Halo', isUnread: true });
  });
  const db = as('parentA');
  await assertFails(db.doc('notes/n1').update({ body: 'diubah' }));
  await assertFails(db.doc('notes/n2').update({ isUnread: false }));
  await assertSucceeds(db.doc('notes/n1').update({ isUnread: false }));
  await assertFails(db.doc('notes/n1').update({ isUnread: true }));
});

test('registrasi wali dengan kode benar berhasil', async () => {
  const db = as('newParent');
  await assertSucceeds(
    registrationBatch(db, 'newParent', '26-A02', 'TC-BBBBBB').commit(),
  );
  // Setelah itu wali bisa membaca dokumen anaknya.
  await assertSucceeds(db.doc('students/26-A02').get());
});

test('registrasi wali dengan kode salah ditolak seluruhnya', async () => {
  const db = as('newParent');
  await assertFails(
    registrationBatch(db, 'newParent', '26-A02', 'TC-SALAH1').commit(),
  );
  // Dibaca sebagai admin: withSecurityRulesDisabled di sini memicu galat
  // 'settings can no longer be changed' pada SDK, bukan galat rules.
  const adminDb = as('admin1');
  const user = await adminDb.doc('users/newParent').get();
  const student = await adminDb.doc('students/26-A02').get();
  if (user.exists || student.data().isParentActive) {
    throw new Error('Batch gagal tetapi sebagian data tersimpan');
  }
});

test('kode yang sudah dipakai tidak bisa dipakai lagi', async () => {
  const db = as('intruder');
  await assertFails(
    registrationBatch(db, 'intruder', '26-A01', 'TC-AAAAAA').commit(),
  );
});

test('profil wali tanpa klaim buku ditolak', async () => {
  const db = as('newParent');
  await assertFails(
    db.doc('users/newParent').set({
      role: 'parent',
      studentBookNo: '26-A01',
      activationCode: 'TC-AAAAAA',
    }),
  );
});

test('wali baru tidak bisa mendaftar sebagai admin', async () => {
  const db = as('newParent');
  await assertFails(
    registrationBatch(db, 'newParent', '26-A02', 'TC-BBBBBB', {
      role: 'admin',
    }).commit(),
  );
});

test('mutasi siswa nonaktif ditolak untuk guru dan admin (D-1)', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await ctx.firestore().doc('students/26-A03').set({
      bookNo: '26-A03',
      name: 'Anak Nonaktif',
      isParentActive: false,
      isActive: false,
      balance: 0,
      totalDeposits: 0,
      totalWithdrawals: 0,
    });
  });
  const mutation = { studentBookNo: '26-A03', amount: 1000, isCredit: true };
  await assertFails(as('teacher1').doc('mutations/nonaktif-guru').set(mutation));
  await assertFails(as('admin1').doc('mutations/nonaktif-admin').set(mutation));
  await env.withSecurityRulesDisabled(async (ctx) => {
    await ctx.firestore().doc('students/26-A04').set({
      bookNo: '26-A04',
      name: 'Anak Aktif',
      isParentActive: false,
      isActive: true,
      balance: 0,
      totalDeposits: 0,
      totalWithdrawals: 0,
    });
  });
  await assertSucceeds(
    as('teacher1').doc('mutations/aktif-true').set({
      studentBookNo: '26-A04',
      amount: 10000,
      isCredit: true,
    }),
  );
  // Siswa aktif dan siswa lama tanpa field isActive tetap bisa.
  await assertSucceeds(
    as('teacher1').doc('mutations/aktif').set({
      studentBookNo: '26-A01',
      amount: 10000,
      isCredit: true,
    }),
  );
  await assertSucceeds(
    as('admin1').doc('mutations/tanpa-field').set({
      studentBookNo: '26-A02',
      amount: 10000,
      isCredit: true,
    }),
  );
  // Admin tetap bisa mengaktifkan kembali siswa nonaktif.
  await assertSucceeds(
    as('admin1').doc('students/26-A03').update({ isActive: true }),
  );
});

test('batas setoran minimum dan penarikan guru ditegakkan (A6)', async () => {
  await assertFails(
    as('teacher1').doc('mutations/setoran-kecil').set({
      studentBookNo: '26-A01',
      amount: 1000,
      isCredit: true,
    }),
  );
  await assertFails(
    as('teacher1').doc('mutations/tarik-besar').set({
      studentBookNo: '26-A01',
      amount: 100000,
      isCredit: false,
    }),
  );
  await assertSucceeds(
    as('admin1').doc('mutations/tarik-admin').set({
      studentBookNo: '26-A01',
      amount: 100000,
      isCredit: false,
    }),
  );
});
