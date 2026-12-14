import 'package:material_ui/material_ui.dart';
import 'package:waterflyiii/generated/l10n/app_localizations.dart';
import 'package:waterflyiii/notifications/application/resources/firefly_currency_resolver.dart';
import 'package:waterflyiii/notifications/application/resources/notification_currency_catalogue.dart';
import 'package:waterflyiii/notifications/presentation/settings/widgets/notification_processing_settings_sections.dart';
import 'package:waterflyiii/notifications/presentation/shared/message_status_card.dart';
import 'package:waterflyiii/notifications/presentation/shared/notification_date_time_formatter.dart';
import 'package:waterflyiii/notifications/presentation/shared/notification_menu_theme.dart';
import 'package:waterflyiii/notifications/presentation/shared/notification_page_header.dart';
import 'package:waterflyiii/notifications/presentation/shared/notification_text_styles.dart';

class NotificationCurrenciesPage extends StatefulWidget {
  const NotificationCurrenciesPage({super.key, required this.catalogue});
  final NotificationCurrencyCatalogue catalogue;

  @override
  State<NotificationCurrenciesPage> createState() =>
      _NotificationCurrenciesPageState();
}

class _NotificationCurrenciesPageState
    extends State<NotificationCurrenciesPage> {
  final ScrollController _scrollController = ScrollController();
  bool _initialLoadPending = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await widget.catalogue.load();
      if (!mounted) return;
      setState(() => _initialLoadPending = false);
      await widget.catalogue.load(refreshIfStale: true);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => NotificationMenuTheme(
    child: Scaffold(
      extendBodyBehindAppBar: true,
      appBar: NotificationPageHeader(
        scrollController: _scrollController,
        title: Text(S.of(context).notificationsCurrenciesTitle),
      ),
      body: StreamBuilder<void>(
        stream: widget.catalogue.changes,
        builder: (BuildContext bodyContext, AsyncSnapshot<void> snapshot) =>
            _body(context),
      ),
    ),
  );

  Widget _body(BuildContext context) {
    if (_initialLoadPending) {
      return Padding(
        padding: EdgeInsets.only(
          top: NotificationPageHeader.bodyTopInset(context),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    final S strings = S.of(context);
    final NotificationCurrencyCatalogue catalogue = widget.catalogue;
    final NotificationCurrencySnapshot? snapshot = catalogue.snapshot;
    final List<FireflyCurrency> enabled =
        snapshot?.currencies
            .where((FireflyCurrency currency) => currency.enabled)
            .toList() ??
        <FireflyCurrency>[];
    enabled.sort(
      (FireflyCurrency a, FireflyCurrency b) => a.code.compareTo(b.code),
    );
    return ListView(
      controller: _scrollController,
      physics: const ClampingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        16,
        NotificationPageHeader.bodyTopInset(context),
        16,
        NotificationPageHeader.bodyBottomInset(context),
      ),
      children: <Widget>[
        Text(
          strings.notificationsCurrenciesDescription,
          style: context.notificationSectionDescription,
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.sync,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            strings.notificationsCurrenciesSource,
                            style: context.notificationSectionTitle,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            snapshot == null
                                ? strings.notificationsCurrenciesNeverSynced
                                : strings.notificationsCurrenciesUpdated(
                                    formatNotificationDateTime(
                                      context,
                                      snapshot.updatedAt.toLocal(),
                                    ),
                                  ),
                            style: context.notificationSupportingText,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: catalogue.isLoading
                      ? null
                      : () => catalogue.load(forceRefresh: true),
                  icon: const Icon(Icons.refresh),
                  label: Text(strings.notificationsCurrenciesRefresh),
                ),
                if (catalogue.isLoading) ...<Widget>[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          strings.notificationsCurrenciesRefreshPolicy,
          style: context.notificationSupportingText,
        ),
        if (catalogue.error != null) ...<Widget>[
          const SizedBox(height: 16),
          MessageStatusCard(
            status: MessageStatus.warning,
            message: snapshot == null
                ? strings.notificationsCurrenciesLoadFailure
                : strings.notificationsCurrenciesRefreshFailure,
          ),
        ],
        const SizedBox(height: 24),
        if (!catalogue.isLoading && enabled.isEmpty)
          MessageStatusCard(
            status: MessageStatus.informational,
            message: strings.notificationsCurrenciesUnavailable,
          ),
        if (enabled.isNotEmpty)
          NotificationSettingsSection(
            title: strings.notificationsCurrenciesEnabled,
            description: strings.notificationsCurrenciesColumns,
            children: <Widget>[
              _currencyList(context, enabled),
              Text(
                strings.notificationsCurrenciesSharedExplanation,
                style: context.notificationSupportingText,
              ),
            ],
          ),
        const SizedBox(height: 24),
        MessageStatusCard(
          status: MessageStatus.informational,
          title: strings.notificationsCurrenciesManageTitle,
          message: strings.notificationsCurrenciesManageDescription,
        ),
      ],
    );
  }

  Widget _currencyList(
    BuildContext context,
    List<FireflyCurrency> currencies,
  ) => Card(
    margin: EdgeInsets.zero,
    child: Column(
      children: <Widget>[
        for (final (int, FireflyCurrency) entry
            in currencies.indexed) ...<Widget>[
          if (entry.$1 > 0)
            const Divider(height: 1, thickness: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: Text(
              entry.$2.code,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            title: Text(
              entry.$2.name,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
            subtitle:
                entry.$2.enabled &&
                    entry.$2.symbol.isNotEmpty &&
                    currencies
                            .where(
                              (FireflyCurrency currency) =>
                                  currency.symbol == entry.$2.symbol,
                            )
                            .length >
                        1
                ? Text(S.of(context).notificationsCurrenciesSharedSymbol)
                : null,
            trailing: Text(
              entry.$2.symbol.isEmpty
                  ? S.of(context).notificationsCurrenciesNoSymbol
                  : entry.$2.symbol,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
