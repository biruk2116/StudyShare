import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/academic_catalog.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/auth_widgets.dart';
import '../../documents/document_demo.dart';
import '../application/auth_controller.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  String? _university = AcademicCatalog.defaultUniversity;
  String? _department;
  String? _year;
  String? _semester;
  List<String> _departments = AcademicCatalog.defaultDepartments;

  bool _terms = false;
  bool _showDropdownErrors = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  @override
  void initState() {
    super.initState();
    _loadDepartments();
  }

  Future<void> _loadDepartments() async {
    try {
      final list = await DocumentDemo.instance.departments();
      if (mounted && list.isNotEmpty) {
        setState(() {
          _departments = list;
          if (_department != null && !_departments.contains(_department)) {
            _department = null;
          }
        });
      }
    } catch (_) {
      // Fall back to default departments if storage is unavailable.
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: WaveBackground(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact =
                constraints.maxHeight < 760 ||
                MediaQuery.sizeOf(context).width < 360;
            final horizontalPadding = MediaQuery.sizeOf(context).width < 360
                ? 14.0
                : 18.0;
            final gap = compact ? 6.0 : AppSpace.fieldGap;

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                4,
                horizontalPadding,
                16,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: SizedBox(
                            width: 42,
                            height: 42,
                            child: Material(
                              color: AppColors.primarySoft,
                              shape: const CircleBorder(),
                              child: IconButton(
                                onPressed: () => context.go('/login'),
                                tooltip: 'Back to sign in',
                                icon: const Icon(
                                  Icons.chevron_left_rounded,
                                  color: AppColors.navy,
                                  size: 26,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const AuthHeader(compact: true),
                        SizedBox(height: compact ? 4 : 8),
                        Text(
                          'Student Registration',
                          style: Theme.of(context).textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Create your student account to access your department library.',
                          textAlign: TextAlign.center,
                          style: AppTypography.style(
                            fontSize: 12.5,
                            color: AppColors.slate,
                          ),
                        ),
                        SizedBox(height: compact ? 8 : 12),
                        AppTextField(
                          controller: _name,
                          label: 'Full Name',
                          icon: Icons.person_rounded,
                          textInputAction: TextInputAction.next,
                          validator: (v) => v == null || v.trim().length < 2
                              ? 'Enter your full name'
                              : null,
                          compact: true,
                        ),
                        SizedBox(height: gap),
                        AppDropdownField(
                          value: _university,
                          label: 'University',
                          icon: Icons.location_city_rounded,
                          options: AcademicCatalog.universities,
                          showError: _showDropdownErrors,
                          onChanged: (value) =>
                              setState(() => _university = value),
                          compact: true,
                        ),
                        SizedBox(height: gap),
                        AppDropdownField(
                          value: _department,
                          label: 'Department',
                          icon: Icons.account_balance_rounded,
                          options: _departments,
                          showError: _showDropdownErrors,
                          onChanged: (value) =>
                              setState(() => _department = value),
                          compact: true,
                        ),
                        SizedBox(height: gap),
                        LayoutBuilder(
                          builder: (context, fieldConstraints) {
                            final yearField = AppDropdownField(
                              value: _year,
                              label: 'Academic Year',
                              icon: Icons.school_rounded,
                              options: AcademicCatalog.academicYears,
                              showError: _showDropdownErrors,
                              onChanged: (value) =>
                                  setState(() => _year = value),
                              compact: true,
                            );
                            final semField = AppDropdownField(
                              value: _semester,
                              label: 'Semester',
                              icon: Icons.calendar_view_week_rounded,
                              options: AcademicCatalog.semesters,
                              showError: _showDropdownErrors,
                              onChanged: (value) =>
                                  setState(() => _semester = value),
                              compact: true,
                            );
                            if (fieldConstraints.maxWidth < 330) {
                              return Column(
                                children: [
                                  yearField,
                                  SizedBox(height: gap),
                                  semField,
                                ],
                              );
                            }
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: yearField),
                                const SizedBox(width: 8),
                                Expanded(child: semField),
                              ],
                            );
                          },
                        ),
                        SizedBox(height: gap),
                        AppTextField(
                          controller: _email,
                          label: 'Email Address',
                          icon: Icons.mail_rounded,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: _emailValidator,
                          compact: true,
                        ),
                        SizedBox(height: gap),
                        AppTextField(
                          controller: _password,
                          label: 'Password',
                          icon: Icons.lock_rounded,
                          password: true,
                          visible: _showPassword,
                          onToggle: () =>
                              setState(() => _showPassword = !_showPassword),
                          textInputAction: TextInputAction.next,
                          validator: _passwordValidator,
                          compact: true,
                        ),
                        SizedBox(height: gap),
                        AppTextField(
                          controller: _confirmPassword,
                          label: 'Confirm Password',
                          icon: Icons.lock_outline_rounded,
                          password: true,
                          visible: _showConfirmPassword,
                          onToggle: () => setState(
                            () => _showConfirmPassword = !_showConfirmPassword,
                          ),
                          textInputAction: TextInputAction.done,
                          validator: _confirmPasswordValidator,
                          compact: true,
                        ),
                        SizedBox(height: gap),
                        Row(
                          children: [
                            Checkbox(
                              value: _terms,
                              activeColor: AppColors.primary,
                              visualDensity: VisualDensity.compact,
                              onChanged: (value) =>
                                  setState(() => _terms = value ?? false),
                            ),
                            Expanded(
                              child: Wrap(
                                children: [
                                  const Text(
                                    'I agree to the ',
                                    style: TextStyle(
                                      color: AppColors.navy,
                                      fontSize: 12,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _message(
                                      context,
                                      'Terms and Conditions will be available soon.',
                                    ),
                                    child: const Text(
                                      'Terms and Conditions',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Consumer<AuthController>(
                          builder: (context, auth, _) => PrimaryButton(
                            label: 'Create Student Account',
                            icon: Icons.person_add_alt_1_rounded,
                            enabled: _terms,
                            loading: auth.isLoading,
                            compact: true,
                            onPressed: _terms
                                ? () => _submit(context, auth)
                                : null,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Already have an account? ',
                              style: TextStyle(
                                color: AppColors.navy,
                                fontSize: 12,
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.go('/login'),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(48, 40),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                              ),
                              child: const Text(
                                'Back to Sign In',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );

  Future<void> _submit(BuildContext context, AuthController auth) async {
    setState(() => _showDropdownErrors = true);
    if (!_formKey.currentState!.validate() ||
        _university == null ||
        _department == null ||
        _year == null ||
        _semester == null) {
      return;
    }
    try {
      await auth.signUp(
        name: _name.text.trim(),
        email: _email.text.trim(),
        university: _university!,
        department: _department!,
        year: _year!,
        semester: _semester!,
        password: _password.text,
      );
      if (context.mounted) {
        _message(
          context,
          'Student account created for $_department. Please sign in.',
        );
        context.go('/login');
      }
    } catch (e) {
      if (context.mounted) {
        _message(context, e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _passwordValidator(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8 ||
        !RegExp(r'[A-Z]').hasMatch(value) ||
        !RegExp(r'\d').hasMatch(value)) {
      return 'Use 8+ characters with a capital letter and number';
    }
    return null;
  }

  String? _confirmPasswordValidator(String? value) {
    if (value == null || value.isEmpty) return 'Confirm your password';
    if (value != _password.text) return 'Passwords do not match';
    return null;
  }
}

void _message(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
