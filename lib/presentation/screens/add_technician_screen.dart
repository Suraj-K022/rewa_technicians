import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../core/constants/rewa_data.dart';
import '../../core/utils/app_analytics.dart';
import '../../core/utils/app_logger.dart';
import '../../core/utils/app_toast.dart';
import '../../core/utils/launch_helper.dart';
import '../../data/models/submission.dart';
import '../../data/repositories/technician_repo.dart';
import '../providers/directory_provider.dart';

@RoutePage()
class AddTechnicianScreen extends StatefulWidget {
  const AddTechnicianScreen({super.key});

  @override
  State<AddTechnicianScreen> createState() => _AddTechnicianScreenState();
}

class _AddTechnicianScreenState extends State<AddTechnicianScreen> {
  late final FormGroup _form;
  final Set<String> _extraAreas = {};
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _form = FormGroup({
      'name': FormControl<String>(
        value: '',
        validators: [Validators.required, Validators.minLength(2)],
      ),
      'phone': FormControl<String>(
        value: '',
        validators: [
          Validators.required,
          Validators.pattern(r'^[6-9]\d{9}$'),
        ],
      ),
      'categoryId': FormControl<String>(
        value: RewaData.categories.first['id']!,
        validators: [Validators.required],
      ),
      'area': FormControl<String>(
        value: RewaData.localities[1],
        validators: [Validators.required],
      ),
      'experienceYears': FormControl<String>(value: ''),
      'note': FormControl<String>(value: ''),
      'consent': FormControl<bool>(
        value: false,
        validators: [Validators.requiredTrue],
      ),
    });
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  Future<void> _submit(bool isHindi) async {
    _form.markAllAsTouched();
    if (_form.invalid) {
      if (_form.control('consent').value != true) {
        await AppToast.error(
          isHindi
              ? 'कृपया मोबाइल नंबर सार्वजनिक करने की सहमति दें।'
              : 'Please check the consent box to list your number.',
        );
      }
      return;
    }

    setState(() => _submitting = true);
    try {
      final name = (_form.control('name').value as String? ?? '').trim();
      final phone = (_form.control('phone').value as String? ?? '').trim();
      final categoryId = _form.control('categoryId').value as String;
      final area = _form.control('area').value as String;
      final expRaw =
          (_form.control('experienceYears').value as String? ?? '').trim();
      final note = (_form.control('note').value as String? ?? '').trim();

      final submission = TechnicianSubmission(
        name: name,
        phone: phone,
        categoryId: categoryId,
        area: area,
        serviceAreas: _extraAreas.where((a) => a != area).toList(),
        experienceYears: int.tryParse(expRaw) ?? 0,
        note: note,
        consentGiven: true,
        submittedAt: DateTime.now(),
      );

      await context.read<TechnicianRepository>().submitTechnician(submission);
      AppAnalytics.logSubmitTechnician(categoryId, area);

      if (mounted) {
        await AppToast.success(
          isHindi
              ? 'आवेदन प्राप्त हुआ! सत्यापन के बाद 24 घंटे में सूची में जुड़ जाएगा।'
              : 'Submitted! Your profile will go live within 24 hours after verification.',
        );
        if (mounted) context.router.maybePop();
      }
    } catch (e, st) {
      AppLogger.e('Technician submission failed', e, st);
      await AppToast.error(e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHindi = context.select<DirectoryProvider, bool>((p) => p.isHindi);

    return Scaffold(
      appBar: AppBar(
        title: Text(isHindi ? 'अपना काम जोड़ें' : 'List Your Service'),
      ),
      body: SafeArea(
        top: false,
        child: ReactiveForm(
        formGroup: _form,
        child: ListView(
          padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 20.h),
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(14.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isHindi
                          ? 'त्वरित पंजीकरण'
                          : 'Fast Registration via WhatsApp',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    SizedBox(height: 10.h),
                    OutlinedButton.icon(
                      onPressed: LaunchHelper.registerViaWhatsApp,
                      icon: const Icon(Icons.chat, color: Colors.green),
                      label: Text(
                        isHindi
                            ? 'सीधे WhatsApp से नाम जुड़वाएं'
                            : 'Quick Register via WhatsApp',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 12.h),
            Card(
              child: Padding(
                padding: EdgeInsets.all(14.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
            ReactiveTextField<String>(
              formControlName: 'name',
              decoration: InputDecoration(
                labelText: isHindi ? 'पूरा नाम *' : 'Full Name *',
                border: const OutlineInputBorder(),
              ),
              validationMessages: {
                ValidationMessage.required: (_) => isHindi
                    ? 'कृपया सही नाम दर्ज करें'
                    : 'Enter valid name',
                ValidationMessage.minLength: (_) => isHindi
                    ? 'कृपया सही नाम दर्ज करें'
                    : 'Enter valid name',
              },
            ),
            const SizedBox(height: 12),
            ReactiveTextField<String>(
              formControlName: 'phone',
              keyboardType: TextInputType.phone,
              maxLength: 10,
              decoration: InputDecoration(
                labelText:
                    isHindi ? 'मोबाइल / WhatsApp नंबर *' : 'Mobile Number *',
                border: const OutlineInputBorder(),
              ),
              validationMessages: {
                ValidationMessage.required: (_) => isHindi
                    ? 'सही 10 अंकों का मोबाइल नंबर दर्ज करें'
                    : 'Enter valid 10-digit mobile number',
                ValidationMessage.pattern: (_) => isHindi
                    ? 'सही 10 अंकों का मोबाइल नंबर दर्ज करें'
                    : 'Enter valid 10-digit mobile number',
              },
            ),
            const SizedBox(height: 12),
            ReactiveDropdownField<String>(
              formControlName: 'categoryId',
              decoration: InputDecoration(
                labelText: isHindi ? 'काम की श्रेणी' : 'Service Category',
                border: const OutlineInputBorder(),
              ),
              items: RewaData.categories
                  .map(
                    (c) => DropdownMenuItem(
                      value: c['id'],
                      child: Text(isHindi ? c['hi']! : c['en']!),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            ReactiveDropdownField<String>(
              formControlName: 'area',
              decoration: InputDecoration(
                labelText:
                    isHindi ? 'मुख्य क्षेत्र (रीवा)' : 'Primary Area in Rewa',
                border: const OutlineInputBorder(),
              ),
              items: RewaData.localities
                  .where((a) => a != 'All Rewa')
                  .map(
                    (a) => DropdownMenuItem(
                      value: a,
                      child: Text(RewaData.localityLabel(a, isHindi)),
                    ),
                  )
                  .toList(),
            ),
            SizedBox(height: 12.h),
            Text(
              isHindi
                  ? 'अतिरिक्त सेवा क्षेत्र (वैकल्पिक)'
                  : 'Additional Service Areas (Optional)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 6.h),
            Wrap(
              spacing: 6.w,
              runSpacing: 4.h,
              children: RewaData.localities
                  .where((a) => a != 'All Rewa')
                  .map((area) {
                final selected = _extraAreas.contains(area);
                return FilterChip(
                  label: Text(
                    RewaData.localityLabel(area, isHindi),
                    style: TextStyle(fontSize: 12.sp),
                  ),
                  selected: selected,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _extraAreas.add(area);
                      } else {
                        _extraAreas.remove(area);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            ReactiveTextField<String>(
              formControlName: 'experienceYears',
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: isHindi ? 'अनुभव (वर्षों में)' : 'Experience (Years)',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ReactiveTextField<String>(
              formControlName: 'note',
              maxLines: 2,
              decoration: InputDecoration(
                labelText: isHindi
                    ? 'विशेष जानकारी (वैकल्पिक)'
                    : 'Work Details (Optional)',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ReactiveCheckboxListTile(
              formControlName: 'consent',
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                isHindi
                    ? 'मैं इस ऐप में अपना नाम और नंबर सार्वजनिक रूप से दिखाने की सहमति देता हूँ।'
                    : 'I agree to display my name and phone number publicly in this directory.',
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _submitting ? null : () => _submit(isHindi),
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isHindi ? 'जमा करें' : 'Submit for Verification'),
            ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
