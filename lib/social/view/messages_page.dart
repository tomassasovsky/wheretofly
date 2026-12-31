import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messaging_repository/messaging_repository.dart';
import 'package:where_to_fly/app/router/app_routes.dart';
import 'package:where_to_fly/auth/auth_cubit.dart';
import 'package:where_to_fly/auth/auth_navigation.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/messaging/cubit/threads_cubit.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Direct messages inbox.
class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ThreadsCubit(
        messagingRepository: context.read<MessagingRepository>(),
      )..load(),
      child: BlocListener<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            !previous.isAuthenticated && current.isAuthenticated,
        listener: (context, _) => context.read<ThreadsCubit>().load(),
        child: const _MessagesView(),
      ),
    );
  }
}

class _MessagesView extends StatelessWidget {
  const _MessagesView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final signedIn = context.select<AuthCubit, bool>(
      (cubit) => cubit.state.isAuthenticated,
    );
    return BlocBuilder<ThreadsCubit, ThreadsState>(
      builder: (context, state) {
        final Widget content;
        if (!signedIn) {
          content = AppStateView(
            icon: CupertinoIcons.chat_bubble_2,
            title: l10n.messagesRequiresAuth,
            actionLabel: l10n.authLogIn,
            onAction: () => openLogin(context),
          );
        } else {
          content = switch (state.status) {
            ThreadsStatus.initial || ThreadsStatus.loading => const Padding(
                padding: EdgeInsets.only(top: 80),
                child: AppLoadingView(),
              ),
            ThreadsStatus.error => AppStateView(
                icon: CupertinoIcons.wifi_slash,
                title: l10n.messagesLoadFailed,
                actionLabel: l10n.retry,
                onAction: () => unawaited(context.read<ThreadsCubit>().load()),
              ),
            ThreadsStatus.loaded when state.threads.isEmpty => AppStateView(
                icon: CupertinoIcons.chat_bubble_2,
                title: l10n.messagesEmpty,
                message: l10n.messagesEmptySubtitle,
              ),
            ThreadsStatus.loaded => AppGroup(
                dividerIndent: 72,
                children: [
                  for (final thread in state.threads)
                    _ThreadRow(thread: thread),
                ],
              ),
          };
        }
        return AppPage(
          title: l10n.navMessages,
          showBack: false,
          onRefresh:
              signedIn ? () => context.read<ThreadsCubit>().load() : null,
          children: [content],
        );
      },
    );
  }
}

class _ThreadRow extends StatelessWidget {
  const _ThreadRow({required this.thread});

  final ChatThread thread;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final title = thread.displayTitle();
    final last = thread.lastMessageBody ?? '';
    return AppPressable(
      effect: AppPressEffect.highlight,
      radius: AppRadius.sm,
      onPressed: () => unawaited(
        ThreadRoute(threadId: thread.id, $extra: title).push<void>(context),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            AppAvatar(name: title, size: 48),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.headline),
                  if (last.isNotEmpty)
                    Text(
                      last,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.footnote,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
