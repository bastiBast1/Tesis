import 'package:material_ui/material_ui.dart';

import '../../app/mila_route.dart';
import '../../core/widgets/adventure_widgets.dart';
import '../../data/local/app_database.dart';
import '../animations/adventure_motion.dart';
import '../student/adventure_screens.dart';

class ProfilesScreen extends StatefulWidget {
  const ProfilesScreen({super.key, required this.database});

  final AppDatabase database;

  @override
  State<ProfilesScreen> createState() => _ProfilesScreenState();
}

class _ProfilesScreenState extends State<ProfilesScreen> {
  late final _profiles = widget.database.watchProfiles();
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  bool _creating = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.database.createProfile(_name.text);
      if (!mounted) return;
      _name.clear();
      setState(() => _creating = false);
    } catch (_) {
      if (mounted) {
        _showError('No pudimos guardar tu perfil. Inténtalo de nuevo.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _chooseProfile(Profile profile) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.database.selectProfile(profile.id);
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        await Navigator.of(context).push<void>(
          MilaRoute(
            builder: (_) => AdventureMenuScreen(
              profile: profile,
              database: widget.database,
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        _showError('No pudimos elegir tu perfil. Inténtalo de nuevo.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const ControlMotion(child: BackButton()),
        backgroundColor: adventureCream,
        foregroundColor: adventureWood,
        title: const WoodenSign('Perfiles'),
        centerTitle: true,
        toolbarHeight: 72,
      ),
      body: AdventureBackdrop(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                AdventurePanel(
                  child: Text(
                    '¿Quién va a jugar?',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: adventureWood,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                StreamBuilder<List<Profile>>(
                  stream: _profiles,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const AdventurePanel(
                        child: Text('No pudimos cargar los perfiles.'),
                      );
                    }
                    final profiles = snapshot.data;
                    if (profiles == null) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (profiles.isEmpty) {
                      return const AdventurePanel(
                        child: Text('Crea un perfil para empezar.'),
                      );
                    }
                    return Column(
                      children: [
                        for (final profile in profiles)
                          Card(
                            color: adventureCream,
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                              side: const BorderSide(
                                color: Color(0xFFFFDA79),
                                width: 2,
                              ),
                            ),
                            child: ControlMotion(
                              enabled: !_saving,
                              child: ListTile(
                                minTileHeight: 64,
                                leading: CircleAvatar(
                                  backgroundColor: const [
                                    Color(0xFFA9DFF2),
                                    Color(0xFFFFD086),
                                    Color(0xFFBDE087),
                                  ][profile.id % 3],
                                  child: const ExcludeSemantics(
                                    child: Text(
                                      '🧒',
                                      style: TextStyle(fontSize: 25),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  profile.name,
                                  style: const TextStyle(
                                    color: adventureWood,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right_rounded,
                                ),
                                enabled: !_saving,
                                onTap: () => _chooseProfile(profile),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                if (_creating)
                  AdventurePanel(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _name,
                            enabled: !_saving,
                            autofocus: true,
                            maxLength: 30,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              labelText: 'Tu nombre o apodo',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              final name = (value ?? '').trim();
                              if (name.isEmpty) {
                                return 'Escribe tu nombre o apodo.';
                              }
                              if (name.length > 30) {
                                return 'Elige un nombre más corto.';
                              }
                              return null;
                            },
                            onFieldSubmitted: (_) => _saveProfile(),
                          ),
                          const SizedBox(height: 8),
                          ControlMotion(
                            enabled: !_saving,
                            child: FilledButton(
                              style: adventureButtonStyle,
                              onPressed: _saving ? null : _saveProfile,
                              child: const Text('Guardar perfil'),
                            ),
                          ),
                          ControlMotion(
                            enabled: !_saving,
                            child: TextButton(
                              onPressed: _saving
                                  ? null
                                  : () {
                                      _name.clear();
                                      setState(() => _creating = false);
                                    },
                              child: const Text('Cancelar'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ControlMotion(
                    enabled: !_saving,
                    child: FilledButton.icon(
                      style: adventureButtonStyle,
                      onPressed: _saving
                          ? null
                          : () => setState(() => _creating = true),
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      label: const Text('Crear perfil'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
