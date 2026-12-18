import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/theme.dart';
import '../../services/accounts.dart';

class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Image.asset(
        'assets/brand/mark.png',
        width: 46,
        height: 46,
        excludeFromSemantics: true,
      ),
      const SizedBox(width: 6),
      const Expanded(
        child: Text(
          'Field Log',
          style: TextStyle(
            color: cream,
            fontSize: 25,
            fontWeight: FontWeight.bold,
            letterSpacing: -.9,
          ),
        ),
      ),
    ],
  );
}

class Masthead extends StatelessWidget {
  const Masthead({super.key});

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: ColoredBox(
      color: pine,
      child: SafeArea(
        bottom: false,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Image.asset(
                'assets/brand/street.png',
                width: double.infinity,
                excludeFromSemantics: true,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                16,
                MediaQuery.sizeOf(context).width.clamp(320, 480) * .38,
              ),
              child: const BrandTitle(),
            ),
          ],
        ),
      ),
    ),
  );
}

class Login extends StatefulWidget {
  const Login(this.accounts, {super.key});
  final Accounts accounts;
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  late bool create = widget.accounts.isNew;
  final form = GlobalKey<FormState>();
  final pin = TextEditingController();
  String name = '', email = '';
  String? error;
  bool busy = false, hidden = true;
  @override
  void dispose() {
    pin.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      error = await widget.accounts.authenticate(
        email,
        pin.text,
        displayName: create ? name : null,
      );
    } catch (_) {
      error = 'Could not open local storage. Try again.';
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const Masthead(),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 490),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                    child: Form(
                      key: form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            create ? 'Create profile' : 'Welcome back',
                            style: titleStyle,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            create
                                ? 'Set up your field log on this phone.'
                                : 'Sign in to your field log, even offline.',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (create) ...[
                            TextFormField(
                              key: const ValueKey('name'),
                              decoration: const InputDecoration(
                                labelText: 'Full name',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              onChanged: (v) => name = v,
                              validator: (v) =>
                                  v!.trim().isEmpty ? 'Enter your name' : null,
                            ),
                            const SizedBox(height: 16),
                          ],
                          TextFormField(
                            key: const ValueKey('email'),
                            initialValue: email,
                            decoration: const InputDecoration(
                              labelText: 'Email address',
                              prefixIcon: Icon(Icons.mail_outline),
                            ),
                            autocorrect: false,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            onChanged: (v) => email = v,
                            validator: (v) =>
                                RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                    .hasMatch(v!.trim())
                                ? null
                                : 'Enter a valid email',
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const ValueKey('pin'),
                            controller: pin,
                            obscureText: hidden,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            decoration: InputDecoration(
                              labelText: '6-digit PIN',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                tooltip: hidden ? 'Show PIN' : 'Hide PIN',
                                icon: Icon(
                                  hidden
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () =>
                                    setState(() => hidden = !hidden),
                              ),
                            ),
                            validator: (v) =>
                                v!.length != 6 ? 'Enter six digits' : null,
                            onFieldSubmitted: (_) => submit(),
                          ),
                          if (error != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(
                                error!,
                                style: TextStyle(color: colors.error),
                              ),
                            ),
                          const SizedBox(height: 22),
                          FilledButton(
                            onPressed: busy ? null : submit,
                            child: Text(
                              busy
                                  ? 'Please wait…'
                                  : create
                                  ? 'Create profile'
                                  : 'Sign in',
                            ),
                          ),
                          TextButton(
                            onPressed: busy
                                ? null
                                : () => setState(() {
                                    create = !create;
                                    error = null;
                                    pin.clear();
                                    hidden = true;
                                  }),
                            child: Text(
                              create
                                  ? 'Already registered? Sign in'
                                  : 'Create a new profile',
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Profiles and visits stay on this device.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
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

class Profile extends StatelessWidget {
  const Profile(this.accounts, {super.key});
  final Accounts accounts;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: accounts,
    builder: (context, _) {
      if (accounts.active == null) return const SizedBox();
      final colors = Theme.of(context).colorScheme;
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: lime,
                      foregroundColor: pine,
                      child: Text(
                        accounts.name.characters.first.toUpperCase(),
                        style: titleStyle,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    accounts.name,
                    style: titleStyle,
                    textAlign: TextAlign.center,
                  ),
                  Text(accounts.active!, textAlign: TextAlign.center),
                  const SizedBox(height: 36),
                  const Text('Appearance', style: labelStyle),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final mode in ThemeMode.values)
                        ChoiceChip(
                          showCheckmark: false,
                          avatar: Icon(
                            [
                              Icons.brightness_auto_outlined,
                              Icons.light_mode_outlined,
                              Icons.dark_mode_outlined,
                            ][mode.index],
                            size: 20,
                          ),
                          label: Text(['System', 'Light', 'Dark'][mode.index]),
                          selected: accounts.mode == mode,
                          onSelected: (_) async {
                            try {
                              await accounts.appearance(mode);
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Could not save appearance.'),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const Divider(),
                  const SizedBox(height: 20),
                  const Text('Storage & sync', style: labelStyle),
                  const SizedBox(height: 8),
                  const Text(
                    'Visits and photos are saved on this phone. Sync is simulated and does not create a cloud backup.',
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 54),
                      foregroundColor: colors.error,
                    ),
                    onPressed: () async {
                      try {
                        await accounts.signOut();
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Could not sign out. Please try again.',
                              ),
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Sign out'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
