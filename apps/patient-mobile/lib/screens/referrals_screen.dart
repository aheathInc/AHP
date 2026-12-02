import '../features/remaining/remaining_kit.dart';
import 'dart:async';
import '../core/session.dart';
import '../core/l10n.dart';
import 'package:flutter/material.dart';

import '../core/api.dart';
import '../core/theme.dart';

class ReferralsScreen extends StatefulWidget {
  const ReferralsScreen({super.key, this.loadReferrals});

  @visibleForTesting
  final Future<List<Map<String, dynamic>>> Function()? loadReferrals;

  @visibleForTesting
  static List<Map<String, dynamic>> parseResponse(dynamic result) {
    final rows = result is Map ? result['data'] : null;
    if (rows is! List) {
      throw ApiException(
        502,
        'INVALID_RESPONSE',
        L.tr('Rufaa hazikuweza kusomwa. Jaribu tena.'),
      );
    }
    if (rows.any((row) =>
        row is! Map ||
        row['id'] is! String ||
        row['status'] is! String ||
        !const [
          'submitted',
          'received',
          'accepted',
          'in_care',
          'completed',
          'declined',
          'cancelled',
          'expired'
        ].contains(row['status']))) {
      throw ApiException(502, 'INVALID_RESPONSE',
          L.tr('Rufaa hazikuweza kusomwa. Jaribu tena.'));
    }
    return rows
        .cast<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  @override
  State<ReferralsScreen> createState() => _ReferralsScreenState();
}

class _ReferralsScreenState extends State<ReferralsScreen>
    with WidgetsBindingObserver {
  int _request = 0;
  bool _activeOnly = false;
  DateTime? _lastChecked;

  void _identityChanged() {
    _request++;
    if (!mounted) return;
    setState(() {
      _referrals = [];
      _error = L.tr('Akaunti imebadilika. Sasisha rufaa kwa akaunti ya sasa.');
      _lastChecked = null;
      _loading = false;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_load());
  }

  @override
  void dispose() {
    _request++;
    Session.identityChanges.removeListener(_identityChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  List<Map<String, dynamic>> _referrals = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    Session.identityChanges.addListener(_identityChanged);
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  Future<List<Map<String, dynamic>>> _fetch() async {
    final loader = widget.loadReferrals;
    if (loader != null) return loader();
    return ReferralsScreen.parseResponse(await Api.get('/referrals'));
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
      _referrals = [];
    });
    try {
      final rows = await _fetch();
      if (!mounted || request != _request) return;
      setState(() {
        _referrals = rows;
        _lastChecked = DateTime.now();
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = error is ApiException
            ? error.message
            : L.tr('Rufaa hazikuweza kusomwa. Jaribu tena.');
        _loading = false;
      });
    }
  }

  String _status(String value) => switch (value) {
        'submitted' => L.tr('Imetumwa — kituo bado hakijathibitisha kupokea'),
        'received' => L.tr('Imepokelewa — uamuzi wa clinician unasubiri'),
        'accepted' => L.tr('Imekubaliwa — huduma bado haijaanza'),
        'in_care' => L.tr('Huduma imeanza'),
        'completed' => L.tr('Rufaa imekamilika'),
        'declined' => L.tr('Rufaa imekataliwa'),
        'cancelled' => L.tr('Rufaa imeghairiwa'),
        'expired' => L.tr('Rufaa imeisha muda'),
        _ => L.tr('Rufaa inaandaliwa'),
      };

  String _outcome(String value) => switch (value) {
        'care_provided' => L.tr('Huduma imetolewa'),
        'redirected' => L.tr('Ameelekezwa kwenye huduma nyingine'),
        'unable_to_complete' => L.tr('Huduma haikuweza kukamilika'),
        _ => L.tr('Matokeo yamehifadhiwa'),
      };

  String _date(dynamic value) {
    if (value is! String) return '—';
    final parsed = DateTime.tryParse(value)?.toLocal();
    if (parsed == null) return '—';
    return '${parsed.day.toString().padLeft(2, '0')}/${parsed.month.toString().padLeft(2, '0')}/${parsed.year}';
  }

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    return AccountScaffold(
      paletteAware: true,
      appBar: AppBar(title: Text(L.tr('Rufaa Zangu')), actions: [
        IconButton(
            tooltip: L.tr('Sasisha rufaa'),
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh))
      ]),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            AccountNotice(L.tr(
                'Kutumwa kwa rufaa hakumaanishi imekubaliwa. Hali ya kituo na hatua ya huduma huonyeshwa tofauti.')),
            const Padding(padding: EdgeInsets.only(top: 12)),
            SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(L.tr('Onyesha rufaa zinazoendelea tu')),
                value: _activeOnly,
                onChanged: (value) => setState(() => _activeOnly = value)),
            if (_lastChecked != null)
              Text(
                  L.tr('Imekaguliwa: {0}', [
                    '${_lastChecked!.hour.toString().padLeft(2, '0')}:${_lastChecked!.minute.toString().padLeft(2, '0')}'
                  ]),
                  style: Theme.of(context).textTheme.bodySmall),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: AccountLoading(),
              )
            else if (_error != null) ...[
              AccountNotice(_error!),
              const Padding(padding: EdgeInsets.only(top: 12)),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh),
                  label: Text(L.tr('Jaribu tena')),
                ),
              ),
            ] else if (_referrals.isEmpty)
              AccountEmpty(L.tr(
                  'Bado hakuna rufaa. Rufaa itakayoanzishwa na clinician wako itaonekana hapa.'))
            else if (_visible.isEmpty)
              AccountEmpty(L.tr(
                  'Hakuna rufaa inayoendelea. Zima kichujio kuona zilizofungwa.'))
            else
              ..._visible.map(_referralCard),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> get _visible => _referrals
      .where((row) =>
          !_activeOnly ||
          const ['submitted', 'received', 'accepted', 'in_care']
              .contains(row['status']))
      .toList();

  Widget _referralCard(Map<String, dynamic> referral) {
    final destination = referral['destination'] is Map
        ? Map<String, dynamic>.from(referral['destination'] as Map)
        : <String, dynamic>{};
    final source = referral['source'] is Map
        ? Map<String, dynamic>.from(referral['source'] as Map)
        : <String, dynamic>{};
    final destinationFacility = destination['facility'] is Map
        ? Map<String, dynamic>.from(destination['facility'] as Map)
        : <String, dynamic>{};
    final sourceFacility = source['facility'] is Map
        ? Map<String, dynamic>.from(source['facility'] as Map)
        : <String, dynamic>{};
    final status = referral['status'] as String? ?? 'draft';
    final outcome = referral['outcome'] is Map
        ? Map<String, dynamic>.from(referral['outcome'] as Map)
        : null;
    final tone = status == 'completed' ||
            status == 'in_care' ||
            status == 'accepted'
        ? AppPalette.of(context).petrol
        : status == 'declined' || status == 'cancelled' || status == 'expired'
            ? AppPalette.of(context).clay
            : AppPalette.of(context).inkSoft;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AccountPanel(
          padding: EdgeInsets.zero,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(),
              leading: Icon(Icons.alt_route, color: tone),
              title: Text(destinationFacility['name'] as String? ??
                  L.tr('Kituo cha rufaa')),
              subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: AccountStatus(status, label: _status(status))),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                _detail(
                    L.tr('Namba ya rufaa'), referral['id'] as String? ?? '—'),
                if (referral['priority'] is String)
                  _detail(
                      L.tr('Kipaumbele'),
                      switch (referral['priority']) {
                        'emergency' => L.tr('Dharura'),
                        'urgent' => L.tr('Haraka'),
                        _ => L.tr('Kawaida')
                      }),
                if (const ['submitted', 'received'].contains(status))
                  _detail(L.tr('Mwisho wa muda wa kupokea'),
                      _date(referral['expires_at'])),
                _detail(L.tr('Kituo kilichotuma'),
                    sourceFacility['name'] as String? ?? '—'),
                _detail(L.tr('Kituo kinachopokea'),
                    destinationFacility['name'] as String? ?? '—'),
                _detail(L.tr('Sababu ya rufaa'),
                    referral['purpose'] as String? ?? '—'),
                _detail(
                    L.tr('Tarehe ya kutuma'), _date(referral['submitted_at'])),
                _detail(
                    L.tr('Tarehe ya kupokea'), _date(referral['received_at'])),
                _detail(
                    L.tr('Tarehe ya kukubali'), _date(referral['accepted_at'])),
                _detail(
                    L.tr('Huduma ilianza'), _date(referral['care_started_at'])),
                _detail(L.tr('Tarehe ya kukamilika'),
                    _date(referral['completed_at'])),
                if (referral['decline_reason'] is String)
                  _detail(L.tr('Maelezo ya kukataliwa'),
                      referral['decline_reason'] as String),
                if (outcome != null) ...[
                  const Divider(),
                  _detail(L.tr('Matokeo'),
                      _outcome(outcome['status'] as String? ?? '')),
                ],
              ],
            ),
            if (outcome?['follow_up_recommendation'] is String)
              Padding(
                  padding: const EdgeInsets.all(16),
                  child: _detail(L.tr('Ufuatiliaji'),
                      outcome!['follow_up_recommendation'] as String)),
            if (outcome?['patient_instructions'] is String)
              Padding(
                  padding: const EdgeInsets.all(16),
                  child: _detail(L.tr('Maelekezo'),
                      outcome!['patient_instructions'] as String)),
          ])),
    );
  }

  Widget _detail(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                flex: 2,
                child: Text(L.tr(label),
                    style: TextStyle(color: AppPalette.of(context).inkSoft))),
            const SizedBox(width: 12),
            Expanded(flex: 3, child: SelectableText(value)),
          ],
        ),
      );
}
