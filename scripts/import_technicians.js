const fs = require('fs');
const path = require('path');
const admin = require('firebase-admin');

const keyPath = path.join(__dirname, 'serviceAccountKey.json');
if (!fs.existsSync(keyPath)) {
  console.error('Missing scripts/serviceAccountKey.json');
  process.exit(1);
}

const inputArg = process.argv[2] || 'technicians_sample.json';
const dataPath = path.isAbsolute(inputArg)
  ? inputArg
  : path.join(__dirname, inputArg);

if (!fs.existsSync(dataPath)) {
  console.error(`Input JSON not found: ${dataPath}`);
  process.exit(1);
}

const serviceAccount = require(keyPath);
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

const VALID_CATEGORIES = new Set([
  'electrician',
  'plumber',
  'ac_cooler',
  'carpenter',
  'mechanic',
  'water_tanker',
  'painter',
  'mason',
  'ro_purifier',
  'appliance_repair',
]);

const CATEGORY_HINDI_KEYWORDS = {
  electrician: ['इलेक्ट्रीशियन', 'बिजली', 'लाइट'],
  plumber: ['प्लंबर', 'नल', 'पानी'],
  ac_cooler: ['एसी', 'कूलर', 'ac'],
  carpenter: ['बढ़ई', 'कारपेंटर', 'लकड़ी'],
  mechanic: ['मैकेनिक', 'ट्रैक्टर', 'ऑटो', 'बाइक'],
  water_tanker: ['वाटर', 'टैंकर', 'पानी'],
  painter: ['पेंटर', 'पुताई', 'रंग'],
  mason: ['राजमिस्त्री', 'मिस्त्री', 'मकान'],
  ro_purifier: ['आरओ', 'वाटर प्यूरीफायर', 'ro'],
  appliance_repair: ['फ्रिज', 'वॉशिंग मशीन', 'मशीन'],
};

async function importTechnicians() {
  const raw = fs.readFileSync(dataPath, 'utf8');
  const records = JSON.parse(raw);

  if (!Array.isArray(records) || records.length === 0) {
    console.log('No records found in JSON array.');
    return;
  }

  let imported = 0;
  let skipped = 0;
  let batch = db.batch();
  let opsInBatch = 0;

  for (const item of records) {
    const name = String(item.name || '').trim();
    const phone = String(item.phone || '').replace(/\D/g, '');
    const categoryId = String(item.categoryId || '').trim();
    const area = String(item.area || '').trim();
    const serviceAreas = Array.isArray(item.serviceAreas)
      ? item.serviceAreas.map((a) => String(a || '').trim()).filter(Boolean)
      : [];

    if (
      name.length < 2 ||
      !/^[6-9]\d{9}$/.test(phone) ||
      !VALID_CATEGORIES.has(categoryId) ||
      !area
    ) {
      console.warn(`Skipping invalid entry: ${JSON.stringify(item)}`);
      skipped++;
      continue;
    }

    const extraKeywords = Array.isArray(item.searchKeywords)
      ? item.searchKeywords.map((k) => String(k).trim().toLowerCase())
      : [];

    const searchKeywords = Array.from(
      new Set(
        [
          ...name.toLowerCase().split(/\s+/),
          ...area.toLowerCase().split(/\s+/),
          ...serviceAreas.flatMap((a) => a.toLowerCase().split(/\s+/)),
          categoryId.toLowerCase(),
          ...(CATEGORY_HINDI_KEYWORDS[categoryId] || []),
          ...extraKeywords,
        ].filter(Boolean)
      )
    );

    const docRef = db.collection('technicians').doc(`tech_${phone}`);
    batch.set(
      docRef,
      {
        name,
        phone,
        categoryId,
        area,
        serviceAreas,
        experienceYears: Number(item.experienceYears) || 0,
        note: String(item.note || '').trim(),
        searchKeywords,
        isVerified: item.isVerified !== false,
        isActive: item.isActive !== false,
      },
      { merge: true }
    );

    imported++;
    opsInBatch++;

    if (opsInBatch === 450) {
      await batch.commit();
      batch = db.batch();
      opsInBatch = 0;
    }
  }

  if (opsInBatch > 0) {
    await batch.commit();
  }

  console.log(`Done! Imported/updated ${imported} technician(s), skipped ${skipped}.`);
}

importTechnicians().catch((err) => {
  console.error('Import failed:', err);
  process.exit(1);
});
