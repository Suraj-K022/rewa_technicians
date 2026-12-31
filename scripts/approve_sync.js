const fs = require('fs');
const path = require('path');
const admin = require('firebase-admin');

const keyPath = path.join(__dirname, 'serviceAccountKey.json');

if (!fs.existsSync(keyPath)) {
  console.error(
    'Missing scripts/serviceAccountKey.json.\n' +
      'Download it from Firebase Console -> Project settings -> Service accounts -> Generate new private key,\n' +
      'and save it as scripts/serviceAccountKey.json.'
  );
  process.exit(1);
}

const serviceAccount = require(keyPath);

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

async function syncApprovedSubmissions() {
  const snapshot = await db
    .collection('submissions')
    .where('status', '==', 'approved')
    .get();

  if (snapshot.empty) {
    console.log('No submissions with status == "approved" found.');
    return;
  }

  let count = 0;
  for (const doc of snapshot.docs) {
    const data = doc.data();
    const name = String(data.name || '').trim();
    const area = String(data.area || '').trim();
    const categoryId = String(data.categoryId || '').trim();

    const keywords = Array.from(
      new Set(
        [
          ...name.toLowerCase().split(/\s+/),
          ...area.toLowerCase().split(/\s+/),
          categoryId.toLowerCase(),
        ].filter(Boolean)
      )
    );

    await db.collection('technicians').doc(doc.id).set(
      {
        name,
        phone: String(data.phone || '').trim(),
        categoryId,
        area,
        experienceYears: Number(data.experienceYears) || 0,
        note: String(data.note || '').trim(),
        searchKeywords: keywords,
        isVerified: true,
        isActive: true,
      },
      { merge: true }
    );

    await doc.ref.update({
      status: 'published',
      publishedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    count++;
    console.log(`Published: ${name} (${categoryId} - ${area}) -> technicians/${doc.id}`);
  }

  console.log(`Done! Published ${count} technician(s).`);
}

syncApprovedSubmissions().catch((err) => {
  console.error('Sync failed:', err);
  process.exit(1);
});
