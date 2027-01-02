import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_shell.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../cubit/profil_cubit.dart';
import '../cubit/profil_state.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProfilCubit>().loadProfil();
  }

  @override
  Widget build(BuildContext context) => AppShell(
        currentIndex: 4,
        child: Scaffold(
          backgroundColor: AppColors.grabSurface,
          appBar: AppBar(
            title: const Text(AppStrings.profilTitle),
            backgroundColor: AppColors.grabGreen,
            foregroundColor: Colors.white,
          ),
          body: BlocBuilder<ProfilCubit, ProfilState>(
            builder: (context, state) {
              if (state is ProfilLoading || state is ProfilInitial) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.grabGreen),
                );
              }
              if (state is ProfilFailure) {
                return _ProfileMessage(
                  message: state.message,
                  onRetry: context.read<ProfilCubit>().loadProfil,
                );
              }
              if (state is! ProfilLoaded) return const SizedBox.shrink();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: AppColors.grabGreenLight,
                            child: Text(
                              state.name.isEmpty
                                  ? 'P'
                                  : state.name[0].toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.grabGreen,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            state.name.isEmpty ? 'Petugas' : state.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text('Petugas Retribusi Sampah'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.email_outlined),
                          title: const Text('Email'),
                          subtitle: Text(
                            state.email.isEmpty ? '-' : state.email,
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.phone_outlined),
                          title: const Text('Nomor telepon'),
                          subtitle: Text(
                            state.phone.isEmpty ? '-' : state.phone,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.logout, color: Colors.red),
                      title: const Text('Keluar'),
                      onTap: () async {
                        await context.read<AuthCubit>().logout();
                        if (context.mounted) context.go(AppRoutes.login);
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );
}

class _ProfileMessage extends StatelessWidget {
  const _ProfileMessage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline,
                  color: Colors.redAccent, size: 48),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text(AppStrings.retryButton),
              ),
            ],
          ),
        ),
      );
}
