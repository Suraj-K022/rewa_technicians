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
const messaging = admin.messaging();

const CATEGORY_LABELS = {
  electrician: 'Electricians',
  plumber: 'Plumbers',
  ac_cooler: 'AC & Cooler Technicians',
  carpenter: 'Carpenters',
  mechanic: 'Mechanics',
  water_tanker: 'Water Tanker Services',
  painter: 'Painters',
  mason: 'Masons & Construction',
  ro_purifier: 'RO & Water Purifier Technicians',
  appliance_repair: 'Fridge & Appliance Technicians',
};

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
  const publishedCategories = new Set();

  for (const doc of snapshot.docs) {
    const data = doc.data();
    const name = String(data.name || '').trim();
    const area = String(data.area || '').trim();
    const serviceAreas = Array.isArray(data.serviceAreas)
      ? data.serviceAreas.map((a) => String(a || '').trim()).filter(Boolean)
      : [];
    const categoryId = String(data.categoryId || '').trim();
    const fcmToken = String(data.fcmToken || '').trim();

    const keywords = Array.from(
      new Set(
        [
          ...name.toLowerCase().split(/\s+/),
          ...area.toLowerCase().split(/\s+/),
          ...serviceAreas.flatMap((a) => a.toLowerCase().split(/\s+/)),
          categoryId.toLowerCase(),
          ...(CATEGORY_HINDI_KEYWORDS[categoryId] || []),
        ].filter(Boolean)
      )
    );

    await db.collection('technicians').doc(doc.id).set(
      {
        name,
        phone: String(data.phone || '').trim(),
        categoryId,
        area,
        serviceAreas,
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

    if (fcmToken) {
      const skillLabel = CATEGORY_LABELS[categoryId] || 'Service Provider';
      try {
        await messaging.send({
          token: fcmToken,
          notification: {
            title: 'Profile Approved! 🎉',
            body: `Hi ${name}, your ${skillLabel} listing in ${area} is now live on Rewa Technicians!`,
          },
          data: {
            category: categoryId,
            area,
          },
        });
        console.log(`Sent approval notification to ${name}`);
      } catch (err) {
        console.warn(`Could not notify ${name} (token expired/invalid): ${err.message}`);
      }
    }

    if (categoryId) publishedCategories.add(categoryId);
    count++;
    console.log(`Published: ${name} (${categoryId} - ${area}) -> technicians/${doc.id}`);
  }

  if (count > 0) {
    const labels = Array.from(publishedCategories)
      .map((id) => CATEGORY_LABELS[id] || id)
      .slice(0, 2);
    const categorySummary = labels.length > 0 ? labels.join(' & ') : 'Technicians';
    const firstCategory = Array.from(publishedCategories)[0] || '';

    try {
      await messaging.send({
        topic: 'rewa_updates',
        notification: {
          title: 'New Verified Technicians in Rewa ⚡',
          body: `New verified ${categorySummary} added in Rewa. Tap to view & call directly!`,
        },
        data: firstCategory ? { category: firstCategory } : { route: 'rewatech://technicians' },
      });
      console.log(`Broadcasted topic notification to rewa_updates (${categorySummary})`);
    } catch (err) {
      console.warn(`Topic broadcast failed: ${err.message}`);
    }
  }

  console.log(`Done! Published ${count} technician(s).`);
}

syncApprovedSubmissions().catch((err) => {
  console.error('Sync failed:', err);
  process.exit(1);
});
