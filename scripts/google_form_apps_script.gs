/**
 * Google Form -> Firestore `submissions` Onboarding Script
 *
 * Setup:
 * 1. Create a Google Form with these questions:
 *    - Full Name (Short answer, required)
 *    - Mobile Number (Short answer, required, 10-digit number)
 *    - Service Category (Multiple choice / Dropdown, required):
 *        Electrician | Plumber | AC & Cooler | Carpenter | Tractor & Auto Mechanic | Water Tanker
 *    - Area in Rewa (Dropdown, required):
 *        Sirmaur Chauraha | Civil Lines | University Road | Narendra Nagar | Ratahara | Boda Bag | Padra | Chorhat / Gurh Road | Huzur Rural
 *    - Experience Years (Short answer, optional)
 *    - Work Details (Paragraph, optional)
 *    - Consent (Checkboxes, required):
 *        "I agree to display my name and phone number publicly in Rewa Technicians."
 *
 * 2. In the Google Form, click (More / 3 dots) -> Apps Script.
 * 3. Paste this entire file and save.
 * 4. Click Triggers (clock icon on left) -> Add Trigger:
 *    - Function: onFormSubmit
 *    - Event source: From form
 *    - Event type: On form submit
 */

const FIREBASE_PROJECT_ID = 'rewa-technicians';

const CATEGORY_MAP = {
  'electrician': 'electrician',
  'plumber': 'plumber',
  'ac & cooler': 'ac_cooler',
  'carpenter': 'carpenter',
  'tractor & auto mechanic': 'mechanic',
  'mechanic': 'mechanic',
  'water tanker': 'water_tanker',
};

function onFormSubmit(e) {
  if (!e || !e.response) return;

  const responses = e.response.getItemResponses();
  let name = '';
  let phone = '';
  let categoryRaw = '';
  let area = 'Sirmaur Chauraha';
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
