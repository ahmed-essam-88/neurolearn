import 'package:material_ui/material_ui.dart';
import '../auth.dart';
import '../main.dart';

String authError(String code) {
  switch (code) {
    case 'offline':
      return tr('No internet connection. You can keep using the app without an account.', 'لا يوجد اتصال بالإنترنت. يمكنك استخدام التطبيق بدون حساب.');
    case 'exists':
      return tr('This email already has an account. Try signing in.', 'هذا البريد لديه حساب بالفعل. جرّب تسجيل الدخول.');
    case 'invalid':
      return tr('Wrong email or password.', 'البريد أو كلمة المرور غير صحيحة.');
    case 'weak':
      return tr('Password must be at least 6 characters.', 'يجب أن تكون كلمة المرور 6 أحرف على الأقل.');
    case 'bademail':
      return tr('That email address looks wrong.', 'عنوان البريد يبدو غير صحيح.');
    case 'toomany':
      return tr('Too many attempts. Wait a few minutes and try again.', 'محاولات كثيرة. انتظر بضع دقائق وحاول مجدداً.');
    case 'disabled':
      return tr('This account is disabled.', 'هذا الحساب معطّل.');
    default:
      return tr('Something went wrong. Try again.', 'حدث خطأ. حاول مجدداً.');
  }
}

/// Optional account screen: sign in, create account, reset password, verify
/// email, sign out. The app works fully without it (guest mode).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _pw = TextEditingController();
  bool _register = false, _busy = false;
  String? _msg;
  bool _isError = false;

  Future<void> _run(Future<void> Function() f, {String? ok}) async {
    setState(() { _busy = true; _msg = null; });
    try {
      await f();
      if (!mounted) return;
      setState(() { _msg = ok; _isError = false; });
    } on AuthException catch (e) {
      if (mounted) setState(() { _msg = authError(e.code); _isError = true; });
    } catch (_) {
      if (mounted) setState(() { _msg = authError('unknown'); _isError = true; });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool _valid() {
    final e = _email.text.trim();
    if (!e.contains('@') || !e.contains('.')) {
      setState(() { _msg = authError('bademail'); _isError = true; });
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Account', 'الحساب'))),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: auth,
          builder: (context, _) => ListView(padding: const EdgeInsets.all(24), children: [
            if (auth.signedIn) ...[
              ListTile(leading: const Icon(Icons.account_circle, size: 40), title: Text(auth.email ?? ''), subtitle: Text(auth.emailVerified ? tr('Email verified', 'تم تأكيد البريد') : tr('Email not verified yet', 'لم يتم تأكيد البريد بعد'))),
              if (!auth.emailVerified) ...[
                FilledButton.tonal(onPressed: _busy ? null : () => _run(auth.refreshVerified, ok: tr('Status refreshed.', 'تم تحديث الحالة.')), child: Text(tr('I verified it, refresh', 'أكدته، حدّث'))),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: _busy ? null : () => _run(auth.sendVerification, ok: tr('Verification email sent. Check spam too.', 'تم إرسال رسالة التأكيد. افحص الرسائل غير الهامة أيضاً.')), child: Text(tr('Resend verification email', 'أعد إرسال رسالة التأكيد'))),
                const SizedBox(height: 8),
              ],
              OutlinedButton.icon(icon: const Icon(Icons.logout), onPressed: _busy ? null : () async { await auth.signOut(); }, label: Text(tr('Sign out', 'تسجيل الخروج'))),
              const SizedBox(height: 12),
              Text(tr('Your account only holds your email and password at Firebase. Learning data stays on this phone.', 'حسابك يحفظ البريد وكلمة المرور فقط لدى Firebase. بيانات التعلم تبقى على هذا الهاتف.'), style: Theme.of(context).textTheme.bodySmall),
            ] else ...[
              Icon(Icons.lock_person, size: 64, color: cs.primary),
              const SizedBox(height: 12),
              Text(_register ? tr('Create account', 'إنشاء حساب') : tr('Sign in', 'تسجيل الدخول'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              TextField(controller: _email, keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.email], decoration: InputDecoration(labelText: tr('Email', 'البريد الإلكتروني'))),
              const SizedBox(height: 12),
              TextField(controller: _pw, obscureText: true, decoration: InputDecoration(labelText: tr('Password', 'كلمة المرور'))),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : () {
                  if (!_valid()) return;
                  if (_pw.text.length < 6) { setState(() { _msg = authError('weak'); _isError = true; }); return; }
                  _run(() => _register ? auth.signUp(_email.text.trim(), _pw.text) : auth.signIn(_email.text.trim(), _pw.text),
                      ok: _register ? tr('Account created. We sent a verification email.', 'تم إنشاء الحساب. أرسلنا رسالة تأكيد.') : null);
                },
                child: _busy ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(_register ? tr('Create account', 'إنشاء حساب') : tr('Sign in', 'دخول')),
              ),
              TextButton(onPressed: () => setState(() { _register = !_register; _msg = null; }), child: Text(_register ? tr('I already have an account', 'لدي حساب بالفعل') : tr('Create a new account', 'إنشاء حساب جديد'))),
              if (!_register)
                TextButton(onPressed: _busy ? null : () { if (_valid()) _run(() => auth.sendReset(_email.text.trim()), ok: tr('If that email has an account, a reset link was sent.', 'إن كان للبريد حساب فقد أُرسل رابط إعادة التعيين.')); }, child: Text(tr('Forgot password?', 'نسيت كلمة المرور؟'))),
              const SizedBox(height: 8),
              Text(tr('Accounts are optional. Without one, everything works on this device as a guest.', 'الحساب اختياري. بدونه يعمل كل شيء على هذا الجهاز كضيف.'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
            ],
            if (_msg != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(_msg!, textAlign: TextAlign.center, style: TextStyle(color: _isError ? cs.error : cs.primary))),
          ]),
        ),
      ),
    );
  }
}
