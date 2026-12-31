import 'dart:async';

import 'package:auth_repository/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messaging_repository/messaging_repository.dart';
import 'package:where_to_fly/l10n/gen/app_localizations.dart';
import 'package:where_to_fly/messaging/cubit/chat_cubit.dart';
import 'package:where_to_fly/ui/ui.dart';

/// Single thread chat view with message bubbles.
class ChatPage extends StatefulWidget {
  const ChatPage({
    required this.threadId,
    required this.title,
    super.key,
  });

  final String threadId;
  final String title;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChatCubit(
        messagingRepository: context.read<MessagingRepository>(),
        authRepository: context.read<AuthRepository>(),
        threadId: widget.threadId,
      )..load(),
      child: _ChatView(
        title: widget.title,
        controller: _controller,
      ),
    );
  }
}

class _ChatView extends StatelessWidget {
  const _ChatView({
    required this.title,
    required this.controller,
  });

  final String title;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CupertinoPageScaffold(
      backgroundColor: context.palette.background,
      navigationBar: AppNavigationBar(title: title),
      child: BlocConsumer<ChatCubit, ChatState>(
        listenWhen: (previous, current) =>
            previous.status == ChatStatus.sending &&
            current.status == ChatStatus.loaded,
        listener: (context, state) {
          if (state.errorMessage == null) {
            controller.clear();
            return;
          }
          // The text stays in the field to try again.
          context.showToast(l10n.chatSendFailed, tone: AppTone.critical);
        },
        builder: (context, state) => Column(
          children: [
            Expanded(child: _messages(context, state)),
            AppComposer(
              controller: controller,
              placeholder: l10n.chatInputHint,
              sendLabel: l10n.send,
              sending: state.status == ChatStatus.sending,
              onSend: () => unawaited(
                context.read<ChatCubit>().send(controller.text),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _messages(BuildContext context, ChatState state) {
    final l10n = AppLocalizations.of(context);
    if (state.messages.isEmpty) {
      return switch (state.status) {
        ChatStatus.error => AppStateView(
            icon: CupertinoIcons.wifi_slash,
            title: l10n.chatLoadFailed,
            actionLabel: l10n.retry,
            onAction: () => unawaited(context.read<ChatCubit>().load()),
          ),
        ChatStatus.initial || ChatStatus.loading => const AppLoadingView(),
        _ => AppStateView(
            icon: CupertinoIcons.chat_bubble_2,
            title: l10n.chatEmpty,
          ),
      };
    }
    final messages = state.messages.reversed.toList();
    return LayoutBuilder(
      builder: (context, constraints) => ListView.builder(
        // Starts at the newest message, at the bottom.
        reverse: true,
        padding: EdgeInsets.fromLTRB(
          AppSpacing.sm,
          MediaQuery.paddingOf(context).top + AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.sm,
        ),
        itemCount: messages.length,
        itemBuilder: (context, index) => _Bubble(
          text: messages[index].body,
          isMine: messages[index].senderId == state.currentUserId,
          maxWidth: constraints.maxWidth * 0.78,
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.text,
    required this.isMine,
    required this.maxWidth,
  });

  final String text;
  final bool isMine;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    const round = Radius.circular(20);
    const corner = Radius.circular(6);
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        constraints: BoxConstraints(maxWidth: maxWidth),
        decoration: BoxDecoration(
          color: isMine ? palette.ink : palette.surface,
          borderRadius: BorderRadius.only(
            topLeft: round,
            topRight: round,
            bottomLeft: isMine ? round : corner,
            bottomRight: isMine ? corner : round,
          ),
        ),
        child: Text(
          text,
          style: context.text.body.copyWith(
            color: isMine ? palette.onInk : palette.ink,
          ),
        ),
      ),
    );
  }
}
