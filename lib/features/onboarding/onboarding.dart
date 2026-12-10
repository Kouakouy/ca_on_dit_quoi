import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/network/api.dart';
import '../../core/widgets/components.dart';
import '../profile/avatars.dart';
import '../profile/profile_data.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ScreenBody(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
        children: [
          const Align(alignment: Alignment.centerLeft, child: Brand()),
          const SizedBox(height: 18),
          const Artwork(
            minimumHeight: 305,
            padding: EdgeInsets.all(19),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _WelcomeTag(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        'ABIDJAN,\nON EST LÀ !',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 23,
                          height: 1.02,
                          letterSpacing: -0.7,
                        ),
                      ),
                    ),
                    Text(
                      'LAGUNE',
                      style: TextStyle(
                        color: Palette.orange,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Tu connais vraiment\nton pays ?',
            style: Theme.of(context).textTheme.headlineLarge
                ?.copyWith(fontSize: 37),
          ),
          const SizedBox(height: 12),
          const Text(
            'Culture, nouchi, proverbes, bons plats. La Côte d’Ivoire se joue ici.',
            style: TextStyle(color: Palette.muted),
          ),
          const SizedBox(height: 19),
          FilledButton(
            onPressed: () => context.push('/bienvenue/profil'),
            child: const Text('Commencer  →'),
          ),
        ],
      ),
    ),
  );
}

class _WelcomeTag extends StatelessWidget {
  const _WelcomeTag();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0x66FFFFFF),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0x55FFFFFF)),
    ),
    child: const Padding(
      padding: EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('●', style: TextStyle(color: Palette.orange, fontSize: 12)),
          SizedBox(width: 6),
          Text(
            '100 % IVOIRIEN',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    ),
  );
}

class CreateProfilePage extends ConsumerStatefulWidget {
  const CreateProfilePage({super.key});

  @override
  ConsumerState<CreateProfilePage> createState() => _CreateProfilePageState();
}

class _CreateProfilePageState extends ConsumerState<CreateProfilePage> {
  final _form = GlobalKey<FormState>();
  final _nickname = TextEditingController();
  String _avatar = avatarKeys.first;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _nickname.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authProvider.notifier)
          .createProfile(_nickname.text.trim(), _avatar);
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ton profil')),
    body: SafeArea(
      child: Form(
        key: _form,
        child: ScreenBody(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Palette.paleGreen, Palette.paper],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(23),
              ),
              child: Row(
                children: [
                  Avatar(avatarKey: _avatar, size: 62),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Fais-toi connaître',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontSize: 27),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ton pseudo et ton avatar seront visibles dans les classements.',
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _nickname,
              enabled: !_busy,
              maxLength: 24,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Pseudonyme',
                hintText: 'Awa 225',
              ),
              validator: (value) => (value ?? '').trim().runes.length < 3
                  ? 'Choisis un pseudo d’au moins 3 caractères.'
                  : null,
            ),
            const SizedBox(height: 16),
            Text(
              'Choisis ton avatar',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final key in avatarKeys)
                  Semantics(
                    label: avatarName(key),
                    selected: key == _avatar,
                    button: true,
                    child: GestureDetector(
                      onTap: _busy ? null : () => setState(() => _avatar = key),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: key == _avatar
                                ? Palette.forest
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Avatar(avatarKey: key, size: 52),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            if (_error case final value?) ...[
              Text(
                value,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 10),
            ],
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: Text(_busy ? 'Création…' : 'Créer mon profil'),
            ),
          ],
        ),
      ),
    ),
  );
}
