import '../features/remaining/remaining_kit.dart';
import 'afpe_report_screen.dart';
import '../core/l10n.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/api.dart' show ApiException;
import '../core/care_continuity.dart';
import '../core/session.dart';
import '../core/theme.dart';
import 'checkins_screen.dart';
import 'thread_screen.dart';

class CareContinuityScreen extends StatefulWidget {
  const CareContinuityScreen({super.key, this.repository});
  final CareContinuityRepository? repository;
  @override
  State<CareContinuityScreen> createState() => _CareContinuityScreenState();
}

class _CareContinuityScreenState extends State<CareContinuityScreen>
    with WidgetsBindingObserver {
  late final CareContinuityRepository _repo;
  CareOverview? _data;
  List<Map<String, dynamic>> _doses = [];
  String? _profile, _owner, _error, _notice;
  bool _loading = true, _busy = false, _signedOut = false, _foreground = true;
  int _generation = 0, _tab = 0, _pollCount = 0;
  Timer? _poll;
  final Map<String, String> _keys = {};
  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? CareContinuityRepository();
    Session.identityChanges.addListener(_identityChanged);
    WidgetsBinding.instance.addObserver(this);
    _load();
    // Bounded in-app freshness; not a background notification or handset alarm.
    _poll = Timer.periodic(const Duration(seconds: 60), (_) {
      if (_pollCount++ >= 30) {
        _poll?.cancel();
        return;
      }
      if (_foreground && !_busy && !_loading && !_signedOut) _load(quiet: true);
    });
  }

  @override
  void dispose() {
    _generation++;
    _poll?.cancel();
    _keys.clear();
    Session.identityChanges.removeListener(_identityChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
  }

  void _identityChanged() {
    _generation++;
    _poll?.cancel();
    _keys.clear();
    if (!mounted) return;
    setState(() {
      _data = null;
      _doses = [];
      _profile = null;
      _owner = null;
      _error = null;
      _notice = null;
      _signedOut = true;
      _loading = false;
      _busy = false;
    });
  }

  Future<bool> _current(int revision, String? owner) async {
    if (!mounted || _signedOut || revision != _generation || owner == null)
      return false;
    final active = await Session.userId();
    return mounted &&
        !_signedOut &&
        revision == _generation &&
        active == owner &&
        _owner == owner;
  }

  Future<void> _load({bool more = false, bool quiet = false}) async {
    if (_signedOut || _busy) return;
    final generation = ++_generation;
    final owner = await Session.userId();
    if (!mounted || generation != _generation || _signedOut) return;
    _owner = owner;
    if (owner == null) {
      _identityChanged();
      return;
    }
    setState(() {
      _loading = !quiet;
      _error = null;
    });
    try {
      final data = await _repo.overview(
          profileId: _profile, cursor: more ? _data?.nextCursor : null);
      if (!await _current(generation, owner)) return;
      setState(() {
        _data = data;
        _profile = data.patient['id'] as String;
        _doses = more ? [..._doses, ...data.doses] : data.doses;
      });
    } catch (e) {
      if (await _current(generation, owner))
        setState(() {
          _data = null;
          _doses = [];
          _error = e is ApiException
              ? e.message
              : L.tr('Ufuatiliaji haujapatikana. Jaribu tena.');
        });
    } finally {
      if (await _current(generation, owner)) setState(() => _loading = false);
    }
  }

  Future<void> _mutate(String fingerprint,
      Future<void> Function(String key) operation, String message) async {
    if (_busy || _signedOut) return;
    final generation = _generation, owner = _owner;
    final key = _keys.putIfAbsent(fingerprint, newCareRequestKey);
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await operation(key);
      if (!await _current(generation, owner)) return;
      _keys.remove(fingerprint);
      setState(() {
        _busy = false;
        _notice = message;
      });
      await _load();
    } catch (e) {
      if (await _current(generation, owner))
        setState(() {
          if (e is ApiException && {400, 403, 404, 409, 422}.contains(e.status))
            _keys.remove(fingerprint);
          _error = e is ApiException
              ? e.message
              : L.tr(
                  'Seva haijathibitisha jibu. Tumia Sasisha kabla ya kujaribu tena.');
          _busy = false;
        });
    }
  }

  String _when(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '');
    return date == null
        ? '—'
        : DateFormat('dd MMM, HH:mm').format(date.toLocal());
  }

  String _doseLabel(String value) =>
      {
        'taken': L.tr('Nimethibitisha nimetumia'),
        'patient_reported_skipped': L.tr('Nimeripoti sikutumia'),
        'patient_reported_delayed': L.tr('Nimeripoti kuchelewa'),
        'not_confirmed': L.tr('Bado haijathibitishwa'),
        'upcoming': L.tr('Inakuja'),
      }[value] ??
      value;
  Widget _message(String message, {bool problem = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AccountNotice(message, danger: problem));
  Widget _panel(List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AccountPanel(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children)));
  Widget _dose(Map<String, dynamic> d) {
    final state = d['state'] as String? ?? 'not_confirmed';
    final confirmedTiming =
        d['schedule_status'] == 'active' || d['schedule_status'] == 'paused';
    final canReport = confirmedTiming &&
        {'unreported', 'delayed'}.contains(d['reported_status']) &&
        (DateTime.tryParse(d['scheduled_at'] as String)
                ?.isAfter(DateTime.now()) ==
            false);
    return _panel([
      Row(children: [
        Icon(Icons.medication_outlined, color: AppPalette.of(context).petrol),
        const SizedBox(width: 10),
        Expanded(
            child: Text(d['medication_name'] as String,
                style:
                    const TextStyle(fontWeight: FontWeight.w500, fontSize: 18)))
      ]),
      const Padding(padding: EdgeInsets.only(top: 10)),
      Text('${d['dosage']} · ${_when(d['scheduled_at'])}'),
      const Padding(padding: EdgeInsets.only(top: 6)),
      AccountStatus(
          state == 'taken'
              ? 'completed'
              : state == 'patient_reported_delayed'
                  ? 'pending'
                  : state,
          label: _doseLabel(state),
          key: ValueKey('dose-state-${d['id']}')),
      if (!confirmedTiming) ...[
        const Padding(padding: EdgeInsets.only(top: 8)),
        Text(
            L.tr(
                'Daktari bado hajathibitisha muda wa kikumbusho. Fuata maagizo yako; usibadili matumizi kutokana na saa iliyoonyeshwa.'),
            style:
                TextStyle(fontSize: 13, color: AppPalette.of(context).inkSoft))
      ],
      if (canReport) ...[
        const Padding(padding: EdgeInsets.only(top: 14)),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final choice in [
            ('taken', L.tr('Nimetumia')),
            ('missed', L.tr('Sikutumia')),
            ('delayed', L.tr('Nimechelewa'))
          ])
            OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _mutate(
                        'dose:${d['id']}:${d['version']}:${choice.$1}',
                        (key) => _repo.reportDose(d, choice.$1, key),
                        L.tr('Jibu lako limethibitishwa na seva.')),
                child: Text(choice.$2)),
        ])
      ],
    ]);
  }

  List<Widget> _medications(CareOverview data) => [
        _message(L.tr(
            'Kikumbusho si uthibitisho wa kutumia dawa. Usipojibu, mfumo huonyesha “Bado haijathibitishwa”; hauandiki kwamba hukutumia dawa.')),
        if (_doses.isEmpty)
          _panel([
            Text(L.tr('Hakuna dozi kwenye kipindi hiki.'),
                style: const TextStyle(fontWeight: FontWeight.w500)),
            const Padding(padding: EdgeInsets.only(top: 6)),
            Text(L.tr(
                'Ratiba huonekana baada ya daktari kuthibitisha muda wa dawa kwenye prescription yako.'))
          ]),
        ..._doses.map(_dose),
        if (data.nextCursor != null)
          OutlinedButton(
              onPressed: _loading || _busy ? null : () => _load(more: true),
              child: Text(L.tr('Onyesha zaidi'))),
        if (data.plans.isNotEmpty) ...[
          const Padding(padding: EdgeInsets.only(top: 12)),
          Text(L.tr('Ratiba zilizowekwa na daktari'),
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
          const Padding(padding: EdgeInsets.only(top: 12)),
          ...data.plans.map((item) {
            final plan = item['plan'] == null ? null : careObject(item['plan']);
            return _panel([
              Text(item['medication_name']?.toString() ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w500)),
              const Padding(padding: EdgeInsets.only(top: 6)),
              Text(plan == null
                  ? L.tr('Muda wa kikumbusho haujawekwa.')
                  : '${(plan['times'] as List).join(' · ')}  (${plan['timezone']})'),
              if (plan != null)
                Text(
                    L.tr("Kuanzia {0} · {1}",
                        [plan['start_date'], plan['status']]),
                    style: TextStyle(
                        fontSize: 13, color: AppPalette.of(context).inkSoft))
            ]);
          }),
        ],
      ];
  List<Widget> _followup(CareOverview data) => [
        if (data.cycles.isEmpty)
          _panel([
            Text(L.tr('Hakuna mpango wa ufuatiliaji unaoendelea.')),
            const Padding(padding: EdgeInsets.only(top: 8)),
            Text(L.tr(
                'Daktari akipanga ufuatiliaji baada ya consultation, utaonekana hapa.'))
          ]),
        ...data.cycles.map((cycle) => _panel([
              OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) =>
                          AfpeReportScreen(cycleId: cycle['id'] as String))),
                  icon: const Icon(Icons.insights),
                  label: Text(L.tr('Mwenendo wa afya yangu'))),
              Text(L.tr('Mpango wa ufuatiliaji'),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w500)),
              const Padding(padding: EdgeInsets.only(top: 6)),
              Text(L.tr("Mwisho wa kipindi: {0}", [_when(cycle['end_date'])])),
              if (cycle['review_due'] == true) ...[
                const Padding(padding: EdgeInsets.only(top: 8)),
                Text(
                    L.tr(
                        'Kipindi kimeisha; ukaguzi wa daktari unasubiri. Hii haimaanishi umepona.'),
                    style: TextStyle(color: AppPalette.of(context).inkSoft))
              ],
              const Padding(padding: EdgeInsets.only(top: 12)),
              OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ThreadScreen(
                          careThreadId: cycle['care_thread_id'] as String,
                          title: L.tr('Mawasiliano ya ufuatiliaji')))),
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: Text(L.tr('Wasiliana na daktari'))),
              if (careRows(cycle['checkins']).isNotEmpty)
                OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const CheckInsScreen())),
                    icon: const Icon(Icons.checklist),
                    label: Text(L.tr('Jibu maswali ya ufuatiliaji'))),
              ...careRows(cycle['contacts']).map((contact) => Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            '${contact['channel'] == 'phone' ? L.tr('Mawasiliano ya simu') : L.tr('Mazungumzo kwenye app')} · ${_when(contact['scheduled_at'])}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w500)),
                        Text(contact['purpose'] as String),
                        Text(L.tr("Hali: {0}", [contact['status']]),
                            style: TextStyle(
                                color: AppPalette.of(context).inkSoft,
                                fontSize: 13)),
                      ]))),
            ])),
        _message(L.tr(
            'Ratiba ya simu haimaanishi simu imepigwa. Kwa hali ya dharura, tafuta msaada wa haraka; usisubiri ujumbe wa follow-up.')),
      ];
  List<Widget> _reminders(CareOverview data) => [
        _panel([
          Text(L.tr('Vikumbusho vya ujumbe mfupi'),
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
          const Padding(padding: EdgeInsets.only(top: 8)),
          Text(L.tr(
              'Kwa hiari yako, ruhusu ujumbe wa jumla kwenye namba ya akaunti/guardian. Hautajumuisha jina la dawa. Inahitaji SMS provider aliyesanidiwa.')),
          SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(L.tr('Ruhusu SMS')),
              value: data.preference['sms_enabled'] as bool,
              onChanged: _busy
                  ? null
                  : (value) => _mutate(
                      'preference:${data.patient['id']}:${data.preference['version']}:$value',
                      (key) => _repo.preference(data.patient['id'] as String,
                          data.preference['version'] as int, value, key),
                      L.tr('Chaguo la vikumbusho limehifadhiwa.'))),
        ]),
        if (data.reminders.isEmpty)
          _panel([
            Text(L.tr(
                'Hakuna kikumbusho kipya. Vikumbusho hutengenezwa kwa muda uliothibitishwa na daktari.'))
          ]),
        ...data.reminders.map((r) => _panel([
              Text(
                  r['adherence_log_id'] != null
                      ? L.tr('Kikumbusho cha mpango wa dawa')
                      : L.tr('Kikumbusho cha check-in'),
                  style: const TextStyle(fontWeight: FontWeight.w500)),
              const Padding(padding: EdgeInsets.only(top: 6)),
              Text(_when(r['due_at'])),
              Text(L.tr("Delivery: {0}", [r['delivery']]),
                  style: TextStyle(
                      fontSize: 13, color: AppPalette.of(context).inkSoft)),
              if (r['delivery'] == 'simulated')
                Text(
                    L.tr(
                        'Majaribio ya ndani; hakuna SMS ya carrier iliyothibitishwa.'),
                    style: const TextStyle(fontSize: 13)),
              if (r['read_at'] == null)
                TextButton(
                    onPressed: _busy
                        ? null
                        : () => _mutate(
                            'read:${r['id']}',
                            (key) => _repo.markRead(r['id'] as String, key),
                            L.tr('Kikumbusho kimewekwa kuwa kimesomwa.')),
                    child: Text(L.tr('Nimesoma'))),
            ])),
      ];
  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    final data = _data;
    return AccountScaffold(
      paletteAware: true,
      appBar: AppBar(title: Text(L.tr('Ufuatiliaji wangu')), actions: [
        IconButton(
            tooltip: L.tr('Sasisha'),
            onPressed: _busy || _signedOut ? null : () => _load(),
            icon: const Icon(Icons.refresh))
      ]),
      body: SafeArea(
          child: _signedOut
              ? Center(
                  child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: _message(L.tr(
                          'Akaunti imebadilika. Rudi Home kisha ufungue ufuatiliaji upya.'))))
              : RefreshIndicator(
                  onRefresh: () => _load(),
                  child: ListView(
                      padding: const EdgeInsets.all(20),
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        RemainingHero(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(L.tr('TUKO PAMOJA, HATA BAADA YA HUDUMA'),
                                  style: const TextStyle(
                                      fontSize: 12, letterSpacing: 1.2)),
                              const Padding(padding: EdgeInsets.only(top: 10)),
                              Text(L.tr('Hatua ndogo.\nUfuatiliaji wa karibu.'),
                                  style: const TextStyle(
                                      fontSize: 27,
                                      fontWeight: FontWeight.w500,
                                      height: 1.15)),
                              const Padding(padding: EdgeInsets.only(top: 10)),
                              Text(
                                  L.tr(
                                      'Ratiba, majibu yako na mawasiliano ya daktari — sehemu moja.'),
                                  style: const TextStyle(fontSize: 14)),
                            ])),
                        if (_loading)
                          const Padding(
                              padding: EdgeInsets.all(20),
                              child: AccountLoading()),
                        if (_error != null) _message(_error!, problem: true),
                        if (_notice != null) _message(_notice!),
                        if (data != null && !_loading) ...[
                          if (data.profiles.length > 1)
                            SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(children: [
                                  for (final p in data.profiles)
                                    Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8),
                                        child: Semantics(
                                            selected: _profile == p['id'],
                                            button: true,
                                            child: ChoiceChip(
                                                materialTapTargetSize:
                                                    MaterialTapTargetSize
                                                        .padded,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 12),
                                                avatar: CircleAvatar(
                                                    child: Text((p['full_name']
                                                                as String)
                                                            .trim()
                                                            .isEmpty
                                                        ? ''
                                                        : (p['full_name']
                                                                as String)
                                                            .trim()
                                                            .characters
                                                            .first)),
                                                label: Text(
                                                    p['full_name'] as String),
                                                selected: _profile == p['id'],
                                                onSelected: _busy
                                                    ? null
                                                    : (_) {
                                                        _generation++;
                                                        setState(() {
                                                          _profile =
                                                              p['id'] as String;
                                                          _data = null;
                                                          _doses = [];
                                                        });
                                                        _load();
                                                      })))
                                ])),
                          const Padding(padding: EdgeInsets.only(top: 14)),
                          RemainingTabs<int>(
                              options: [
                                (0, L.tr('Dawa')),
                                (1, 'Follow-up'),
                                (2, L.tr('Vikumbusho'))
                              ],
                              value: _tab,
                              onChanged: (value) =>
                                  setState(() => _tab = value)),
                          const Padding(padding: EdgeInsets.only(top: 20)),
                          ...(_tab == 0
                              ? _medications(data)
                              : _tab == 1
                                  ? _followup(data)
                                  : _reminders(data)),
                          Text(
                              L.tr("Taarifa za seva: {0}",
                                  [_when(data.raw['as_of'])]),
                              style: TextStyle(
                                  color: AppPalette.of(context).inkSoft,
                                  fontSize: 12)),
                        ],
                        if (_busy)
                          const Padding(
                              padding: EdgeInsets.all(16),
                              child: AccountLoading()),
                      ]))),
    );
  }
}
