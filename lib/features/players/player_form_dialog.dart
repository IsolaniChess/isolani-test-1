import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/data.dart';
import '../../core/models/models.dart';
import '../../core/ui/design_system.dart';
import 'player_form.dart';

/// What the player form did before it closed.
enum PlayerFormAction { created, updated, deleted }

/// The outcome of the player form: what it did, and to which player.
typedef PlayerFormResult = ({PlayerFormAction action, Player player});

/// Opens the player form: a new player if [player] is null, otherwise an
/// edit of [player] that can also delete it.
///
/// Saves or deletes through the player repository before it closes. Returns
/// what was done, or null if the user cancelled.
Future<PlayerFormResult?> showPlayerFormDialog(
  BuildContext context, {
  Player? player,
}) => showDialog<PlayerFormResult>(
  context: context,
  builder: (context) => PlayerFormDialog(player: player),
);

/// The form to add or edit a player. Open it with [showPlayerFormDialog].
///
/// Enter in any text field saves; Escape cancels.
class PlayerFormDialog extends ConsumerStatefulWidget {
  const PlayerFormDialog({super.key, this.player});

  /// The player to edit, or null to add a new one.
  final Player? player;

  @override
  ConsumerState<PlayerFormDialog> createState() => _PlayerFormDialogState();
}

class _PlayerFormDialogState extends ConsumerState<PlayerFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _rating;
  late final TextEditingController _federation;
  late final TextEditingController _birthYear;
  late final TextEditingController _club;
  late final TextEditingController _fideId;
  ChessTitle? _title;
  var _saving = false;
  var _deleting = false;

  bool get _working => _saving || _deleting;

  bool get _isNew => widget.player == null;

  @override
  void initState() {
    super.initState();
    final values = PlayerFormValues.of(widget.player);
    _firstName = TextEditingController(text: values.firstName);
    _lastName = TextEditingController(text: values.lastName);
    _rating = TextEditingController(text: values.rating);
    _federation = TextEditingController(text: values.federation);
    _birthYear = TextEditingController(text: values.birthYear);
    _club = TextEditingController(text: values.club);
    _fideId = TextEditingController(text: values.fideId);
    _title = values.title;
  }

  @override
  void dispose() {
    for (final controller in [
      _firstName,
      _lastName,
      _rating,
      _federation,
      _birthYear,
      _club,
      _fideId,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  PlayerFormValues get _values => PlayerFormValues(
    firstName: _firstName.text,
    lastName: _lastName.text,
    rating: _rating.text,
    title: _title,
    federation: _federation.text,
    birthYear: _birthYear.text,
    club: _club.text,
    fideId: _fideId.text,
  );

  Future<void> _save() async {
    if (_working || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final player = _values.toPlayer(
        original: widget.player,
        now: ref.read(clockProvider)(),
      );
      final stored = await ref.read(playerRepositoryProvider).save(player);
      if (!mounted) return;
      Navigator.of(context).pop<PlayerFormResult>((
        action: _isNew ? PlayerFormAction.created : PlayerFormAction.updated,
        player: stored,
      ));
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAppSnackBar(
        context,
        'Could not save the player: $error',
        kind: SnackBarKind.error,
      );
    }
  }

  Future<void> _delete() async {
    final player = widget.player!;
    if (_working) return;
    setState(() => _deleting = true);
    try {
      final tournaments = await ref
          .read(tournamentRepositoryProvider)
          .getForPlayer(player.id);
      if (!mounted) return;
      if (tournaments.isNotEmpty) {
        await _showDeleteBlocked(player, tournaments);
        return;
      }
      final confirmed = await showConfirmDialog(
        context,
        title: 'Delete ${player.displayName}?',
        message: 'The player is removed from the player list.',
        confirmLabel: 'Delete',
        destructive: true,
      );
      if (!confirmed || !mounted) return;
      await ref.read(playerRepositoryProvider).delete(player.id);
      if (!mounted) return;
      Navigator.of(context).pop<PlayerFormResult>((
        action: PlayerFormAction.deleted,
        player: player,
      ));
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Could not delete the player: $error',
        kind: SnackBarKind.error,
      );
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Future<void> _showDeleteBlocked(Player player, List<Tournament> tournaments) {
    final theme = Theme.of(context);
    return showDialog<void>(
      context: context,
      builder: (context) => AppDialog(
        icon: Icons.block,
        title: "Can't delete ${player.displayName}",
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Spacing.s,
          children: [
            Text(
              tournaments.length == 1
                  ? 'The player is registered in this tournament:'
                  : 'The player is registered in these tournaments:',
            ),
            for (final tournament in tournaments)
              Text('•  ${tournament.name}', style: theme.textTheme.bodyLarge),
            const Text(
              'Players registered in a tournament are kept, so its pairings '
              'and results stay complete.',
            ),
          ],
        ),
        actions: [
          AppButton(label: 'OK', onPressed: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentYear = ref.read(clockProvider)().year;
    void submit(String _) => _save();

    Widget pair(Widget left, Widget right) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Spacing.l,
      children: [
        Expanded(child: left),
        Expanded(child: right),
      ],
    );

    return AppDialog(
      title: _isNew ? 'Add player' : 'Edit player',
      maxWidth: 560,
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: Spacing.l,
            children: [
              pair(
                AppTextField(
                  label: 'First name',
                  controller: _firstName,
                  isRequired: true,
                  autofocus: true,
                  validator: (text) =>
                      PlayerFieldRules.name(text ?? '', field: 'first name'),
                  onSubmitted: submit,
                ),
                AppTextField(
                  label: 'Last name',
                  controller: _lastName,
                  isRequired: true,
                  validator: (text) =>
                      PlayerFieldRules.name(text ?? '', field: 'last name'),
                  onSubmitted: submit,
                ),
              ),
              pair(
                AppTextField(
                  label: 'Rating',
                  controller: _rating,
                  hint: 'Leave empty if unrated',
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  validator: (text) => PlayerFieldRules.rating(text ?? ''),
                  onSubmitted: submit,
                ),
                AppDropdown<ChessTitle>(
                  label: 'Title',
                  options: ChessTitle.values,
                  optionLabel: (title) =>
                      '${title.abbreviation} – ${TitleBadge.fullName(title)}',
                  value: _title,
                  noneLabel: 'No title',
                  onChanged: _working
                      ? null
                      : (title) => setState(() => _title = title),
                ),
              ),
              pair(
                AppTextField(
                  label: 'Federation',
                  controller: _federation,
                  hint: 'NOR',
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[A-Za-z]')),
                    LengthLimitingTextInputFormatter(3),
                    const _UpperCaseFormatter(),
                  ],
                  validator: (text) => PlayerFieldRules.federation(text ?? ''),
                  onSubmitted: submit,
                ),
                AppTextField(
                  label: 'Birth year',
                  controller: _birthYear,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  validator: (text) => PlayerFieldRules.birthYear(
                    text ?? '',
                    currentYear: currentYear,
                  ),
                  onSubmitted: submit,
                ),
              ),
              pair(
                AppTextField(
                  label: 'Club',
                  controller: _club,
                  onSubmitted: submit,
                ),
                AppTextField(
                  label: 'FIDE ID',
                  controller: _fideId,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  validator: (text) => PlayerFieldRules.fideId(text ?? ''),
                  onSubmitted: submit,
                ),
              ),
            ],
          ),
        ),
      ),
      leadingAction: _isNew
          ? null
          : AppButton.text(
              label: 'Delete',
              icon: Icons.delete_outline,
              onPressed: _working ? null : _delete,
            ),
      actions: [
        AppButton.text(
          label: 'Cancel',
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: _isNew ? 'Add player' : 'Save',
          busy: _saving,
          tooltip: 'Enter',
          onPressed: _deleting ? null : _save,
        ),
      ],
    );
  }
}

/// Upper-cases typed text, for federation codes.
class _UpperCaseFormatter extends TextInputFormatter {
  const _UpperCaseFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
