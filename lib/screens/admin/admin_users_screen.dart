import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../components/primary_button.dart';
import '../../data/admin_data.dart';
import '../../data/app_state.dart';
import 'admin_header.dart';

/// Admin 05 · User & Role Management (UC-23).
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  UserRole? _roleFilter;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final users = _roleFilter == null
            ? state.managedUsers
            : state.managedUsers.where((u) => u.role == _roleFilter).toList();

        return Scaffold(
          backgroundColor: AppColors.alabaster,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AdminHeader(
                  title: 'Users & Roles',
                  subtitle: 'Manage RBAC accounts & port officers (UC-23)',
                ),
                Transform.translate(
                  offset: const Offset(0, -20),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.alabaster,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(AppTheme.radiusSheet),
                      ),
                    ),
                    padding:
                        const EdgeInsets.fromLTRB(Sp.lg, Sp.xl, Sp.lg, Sp.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PrimaryButton(
                          text: '+ Add Staff or Admin Account',
                          onPressed: () => _showAddUserSheet(context),
                        ),
                        const SizedBox(height: Sp.md),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _roleChip(
                                  'All (${state.managedUsers.length})', null),
                              const SizedBox(width: Sp.sm),
                              _roleChip('Admin', UserRole.admin),
                              const SizedBox(width: Sp.sm),
                              _roleChip('Field Officer', UserRole.officer),
                              const SizedBox(width: Sp.sm),
                              _roleChip('Tourist', UserRole.tourist),
                            ],
                          ),
                        ),
                        const SizedBox(height: Sp.md),
                        for (final u in users) ...[
                          AdminCard(
                            padding: const EdgeInsets.all(Sp.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(u.name,
                                              style: AppText.display(14.5)),
                                          const SizedBox(height: 2),
                                          Text(
                                            u.email,
                                            style: AppText.body(12,
                                                color: AppColors.textMuted),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            u.locationOrOrigin,
                                            style: AppText.body(11,
                                                color: AppColors.textSubtle),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        _roleBadge(u.role),
                                        const SizedBox(height: 6),
                                        AdminBadge(
                                          label:
                                              u.active ? 'ACTIVE' : 'SUSPENDED',
                                          textColor: u.active
                                              ? AppColors.valid
                                              : AppColors.invalid,
                                          bgColor: u.active
                                              ? AppColors.validBg
                                              : AppColors.invalidBg,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: Sp.sm),
                                const Divider(height: 1),
                                const SizedBox(height: Sp.xs),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton(
                                      onPressed: () =>
                                          _cycleRole(state, u),
                                      child: Text(
                                        'Switch Role',
                                        style: AppText.body(12,
                                            color: AppColors.coastalAccent,
                                            weight: FontWeight.w700),
                                      ),
                                    ),
                                    const SizedBox(width: Sp.xs),
                                    TextButton(
                                      onPressed: () =>
                                          state.toggleUserActive(u.id),
                                      child: Text(
                                        u.active ? 'Suspend' : 'Activate',
                                        style: AppText.body(
                                          12,
                                          color: u.active
                                              ? AppColors.invalid
                                              : AppColors.valid,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: Sp.sm),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _cycleRole(AppState state, ManagedUser u) {
    final next = switch (u.role) {
      UserRole.tourist => UserRole.officer,
      UserRole.officer => UserRole.admin,
      UserRole.admin => UserRole.tourist,
    };
    state.updateUserRole(u.id, next);
  }

  Widget _roleChip(String label, UserRole? role) {
    final active = _roleFilter == role;
    return GestureDetector(
      onTap: () => setState(() => _roleFilter = role),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.marineSlate : AppColors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
          border: Border.all(
            color: active ? AppColors.marineSlate : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppText.body(
            12,
            weight: FontWeight.w600,
            color: active ? AppColors.white : AppColors.textSlate,
          ),
        ),
      ),
    );
  }

  Widget _roleBadge(UserRole role) {
    return switch (role) {
      UserRole.admin => const AdminBadge(
          label: 'ADMIN',
          textColor: AppColors.white,
          bgColor: AppColors.marineSlate,
        ),
      UserRole.officer => const AdminBadge(
          label: 'OFFICER',
          textColor: AppColors.coastalAccent,
          bgColor: AppColors.softCoastalTint,
        ),
      UserRole.tourist => const AdminBadge(
          label: 'TOURIST',
          textColor: AppColors.textSlate,
          bgColor: AppColors.mistNeutral,
        ),
    };
  }

  void _showAddUserSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final locCtrl = TextEditingController(text: 'Toya Pakeh Harbor');
    UserRole role = UserRole.officer;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppTheme.radiusSheet)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            Sp.xl,
            Sp.xl,
            Sp.xl,
            MediaQuery.viewInsetsOf(ctx).bottom + Sp.xl,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Add Account (UC-23)', style: AppText.display(17)),
                const SizedBox(height: Sp.md),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: Sp.sm),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email Address'),
                ),
                const SizedBox(height: Sp.sm),
                TextField(
                  controller: locCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Port / Unit / Origin'),
                ),
                const SizedBox(height: Sp.sm),
                DropdownButtonFormField<UserRole>(
                  initialValue: role,
                  decoration: const InputDecoration(labelText: 'Assigned Role'),
                  items: const [
                    DropdownMenuItem(
                        value: UserRole.officer, child: Text('Field Officer')),
                    DropdownMenuItem(
                        value: UserRole.admin, child: Text('Admin')),
                    DropdownMenuItem(
                        value: UserRole.tourist, child: Text('Tourist')),
                  ],
                  onChanged: (v) {
                    if (v != null) setSheetState(() => role = v);
                  },
                ),
                const SizedBox(height: Sp.lg),
                PrimaryButton(
                  text: 'Create Account',
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty ||
                        emailCtrl.text.trim().isEmpty) {
                      return;
                    }
                    AppState.instance.addManagedUser(
                      ManagedUser(
                        id: 'USR-${DateTime.now().millisecondsSinceEpoch % 1000}',
                        name: nameCtrl.text.trim(),
                        email: emailCtrl.text.trim(),
                        role: role,
                        locationOrOrigin: locCtrl.text.trim().isEmpty
                            ? 'Klungkung Tourism Office'
                            : locCtrl.text.trim(),
                      ),
                    );
                    Navigator.of(ctx).pop();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
