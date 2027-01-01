/**
 * Google Form -> Firestore `submissions` Onboarding Script
 *
 * Setup:
 * 1. In your Google Form, click (More / 3 dots) -> Apps Script.
 * 2. Paste this entire file and save.
 * 3. Select `setupForm` in the top toolbar and click Run (once) to create/update all questions.
 * 4. Click Triggers (clock icon on left) -> Add Trigger:
 *    - Function: onFormSubmit
 *    - Event source: From form
 *    - Event type: On form submit
 */

const FIREBASE_PROJECT_ID = 'rewa-technicians';

const REWA_AREAS = [
  'Sirmaur Chauraha',
  'Civil Lines',
  'University Road',
  'Narendra Nagar',
  'Nehru Nagar',
  'Vindhya Nagar',
  'Sanjay Nagar',
  'Shanti Nagar',
  'Adarsh Nagar',
  'Boda Bag',
  'Ratahara',
  'Padra',
  'Bichhiya / Housing Board',
  'Kuthulia',
  'Fort Road / Purana Rewa',
  'Transport Nagar',
  'Chorhat / Gurh Road',
  'Huzur Rural',
  'Gurh',
  'Mangawan',
  'Sirmour',
  'Semaria',
  'Teonthar',
  'Raipur Karchuliyan',
  'Jawa',
];

const CATEGORY_MAP = {
  'electrician': 'electrician',
  'plumber': 'plumber',
  'ac & cooler': 'ac_cooler',
  'carpenter': 'carpenter',
  'tractor & auto mechanic': 'mechanic',
  'mechanic': 'mechanic',
  'water tanker': 'water_tanker',
  'painter': 'painter',
  'mason & construction': 'mason',
  'mason': 'mason',
  'ro & water purifier': 'ro_purifier',
  'fridge & appliance': 'appliance_repair',
};

/**
 * Run this function ONCE from the Apps Script editor to auto-create all form questions!
 */
function setupForm() {
  const form = FormApp.getActiveForm();
  // Clear existing questions so re-running setupForm never creates duplicates
  form.getItems().forEach((item) => form.deleteItem(item));

  form.setTitle('Rewa Technicians — Free Registration (रीवा मिस्त्री पंजीकरण)');
  form.setDescription(
    'Register your service for free in the Rewa Technicians directory. Verified numbers go live within 24 hours.'
  );

  form.addTextItem().setTitle('Full Name / पूरा नाम').setRequired(true);

  const phoneItem = form
    .addTextItem()
    .setTitle('Mobile / WhatsApp Number (10 digits)')
    .setRequired(true);
  phoneItem.setValidation(
    FormApp.createTextValidation()
      .requireTextMatchesPattern('^[6-9]\\d{9}$')
      .setHelpText('Enter a valid 10-digit Indian mobile number')
      .build()
  );

  form
    .addListItem()
    .setTitle('Service Category / काम की श्रेणी')
    .setChoiceValues([
      'Electrician',
      'Plumber',
      'AC & Cooler',
      'Carpenter',
      'Tractor & Auto Mechanic',
      'Water Tanker',
      'Painter',
      'Mason & Construction',
      'RO & Water Purifier',
      'Fridge & Appliance',
    ])
    .setRequired(true);

  form
    .addListItem()
    .setTitle('Primary Area in Rewa / मुख्य क्षेत्र')
    .setChoiceValues(REWA_AREAS)
    .setRequired(true);

  form
    .addCheckboxItem()
    .setTitle('Additional Service Areas (Optional) / अन्य क्षेत्र')
    .setChoiceValues(['All Rewa', ...REWA_AREAS]);

  form.addTextItem().setTitle('Experience (Years) / अनुभव');
  form.addParagraphTextItem().setTitle('Work Details (Optional) / विशेष जानकारी');

  form
    .addCheckboxItem()
    .setTitle('Consent / सहमति')
    .setChoiceValues([
      'I agree to display my name and phone number publicly in Rewa Technicians.',
    ])
    .setRequired(true);
}

function onFormSubmit(e) {
  if (!e || !e.response) return;

  const responses = e.response.getItemResponses();
  let name = '';
  let phone = '';
  let categoryRaw = '';
  let area = 'Sirmaur Chauraha';
  let serviceAreas = [];
  let experienceYears = 0;
  let note = '';
  let consentGiven = false;

  responses.forEach((item) => {
    const title = item.getItem().getTitle().toLowerCase();
    const val = item.getResponse();

    if (title.includes('name')) {
      name = String(val || '').trim();
    } else if (title.includes('mobile') || title.includes('phone') || title.includes('whatsapp')) {
      phone = String(val || '').replace(/\D/g, '').slice(-10);
    } else if (title.includes('additional')) {
      serviceAreas = Array.isArray(val) ? val.map((a) => String(a).trim()).filter(Boolean) : [];
    } else if (title.includes('category') || title.includes('service')) {
      categoryRaw = String(val || '').trim().toLowerCase();
    } else if (title.includes('area') || title.includes('locality')) {
      area = String(val || '').trim() || 'Sirmaur Chauraha';
    } else if (title.includes('experience')) {
      experienceYears = parseInt(val, 10) || 0;
    } else if (title.includes('detail') || title.includes('note') || title.includes('work')) {
      note = String(val || '').trim().slice(0, 300);
    } else if (title.includes('consent') || title.includes('agree')) {
      consentGiven = Array.isArray(val) ? val.length > 0 : Boolean(val);
    }
  });

  if (!consentGiven || name.length < 2 || !/^[6-9]\d{9}$/.test(phone)) {
    Logger.log('Skipped invalid/unconsented submission: ' + name + ' / ' + phone);
    return;
  }

  const categoryId = CATEGORY_MAP[categoryRaw] || 'electrician';

  const url =
    'https://firestore.googleapis.com/v1/projects/' +
    FIREBASE_PROJECT_ID +
    '/databases/(default)/documents/submissions';

  const payload = {
    fields: {
      name: { stringValue: name },
      phone: { stringValue: phone },
      categoryId: { stringValue: categoryId },
      area: { stringValue: area },
      serviceAreas: {
        arrayValue: {
          values: serviceAreas.map((a) => ({ stringValue: a })),
        },
      },
      experienceYears: { integerValue: String(experienceYears) },
      note: { stringValue: note },
      consentGiven: { booleanValue: true },
      status: { stringValue: 'pending' },
      submittedAt: { timestampValue: new Date().toISOString() },
      source: { stringValue: 'google_form' },
    },
  };

  const options = {
    method: 'post',
    contentType: 'application/json',
    payload: JSON.stringify(payload),
    muteHttpExceptions: true,
  };

  const res = UrlFetchApp.fetch(url, options);
  Logger.log('Firestore response (' + res.getResponseCode() + '): ' + res.getContentText());
}
