import 'package:flutter/material.dart';

import '../actions.dart';
import '../models.dart';
import '../state.dart';
import '../widgets.dart';

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = WhereScope.of(context);
    final projects = state.list('project');
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeader(
          title: 'Projects',
          subtitle: projects.isEmpty
              ? 'Group related tasks, notes and folders together.'
              : '${projects.length} project${projects.length == 1 ? '' : 's'}',
          actions: [
            FilledButton.icon(
              onPressed: () => newObject(context, 'project'),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New project'),
            ),
          ],
        ),
        Expanded(
          child: projects.isEmpty
              ? EmptyState(
                  icon: Icons.folder_special_outlined,
                  title: 'No projects yet',
                  message: 'A project collects everything about one piece of work — '
                      'its tasks, notes and folders — so you can find it all in one place.',
                  actionLabel: 'Create your first project',
                  onAction: () => newObject(context, 'project'),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(32, 4, 32, 32),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 320,
                    mainAxisExtent: 150,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: projects.length,
                  itemBuilder: (ctx, i) => FadeSlideIn(
                    key: ValueKey(projects[i].id),
                    index: i,
                    child: _ProjectCard(project: projects[i]),
                  ),
                ),
        ),
      ]),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});

  final WObject project;

  @override
  Widget build(BuildContext context) {
    final state = WhereScope.of(context);
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final children = state.detail(project.id)?.children ?? const <WObject>[];
    final tasks = children.where((c) => c.kind == 'task').toList();
    final done = tasks.where((c) => c.isDone).length;
    final notes = children.where((c) => c.kind == 'note').length;
    final other = children.length - tasks.length - notes;

    return HoverCard(
      onTap: () => openDetail(context, project.id),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: _projectCardColor(project.prop('project_color')).withAlpha(30),
            foregroundColor: _projectCardColor(project.prop('project_color')),
            child: Icon(_projectCardIcon(project.prop('project_icon')), size: 19),
          ),
          const Spacer(),
          if (project.prop('priority') == 'high' || project.prop('priority') == 'urgent')
            Pill(project.prop('priority')!.toUpperCase(), color: project.prop('priority') == 'urgent' ? scheme.error : Colors.orange),
          const SizedBox(width: 8),
          Text(timeAgo(project.updatedAt), style: t.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
        ]),
        const SizedBox(height: 12),
        Text(project.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          [
            '${tasks.length} task${tasks.length == 1 ? '' : 's'}',
            '$notes note${notes == 1 ? '' : 's'}',
            if (other > 0) '$other other',
          ].join(' · '),
          style: t.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        if (project.prop('due_date') != null) ...[
          const SizedBox(height: 5),
          Row(children: [
            Icon(Icons.event_outlined, size: 14, color: scheme.onSurfaceVariant),
            const SizedBox(width: 5),
            Text('Due ${DateTime.tryParse(project.prop('due_date')!)?.toLocal().toString().split(' ').first ?? project.prop('due_date')}', style: t.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
          ]),
        ],
        const Spacer(),
        if (tasks.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: done / tasks.length),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => LinearProgressIndicator(
                value: v,
                minHeight: 5,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
          ),
      ]),
    );
  }
}

Color _projectCardColor(String? name) {
  switch (name) {
    case 'blue': return Colors.blue;
    case 'cyan': return Colors.cyan;
    case 'teal': return Colors.teal;
    case 'green': return Colors.green;
    case 'lime': return Colors.lime;
    case 'amber': return Colors.amber;
    case 'orange': return Colors.orange;
    case 'deepOrange': return Colors.deepOrange;
    case 'red': return Colors.red;
    case 'pink': return Colors.pink;
    case 'purple': return Colors.purple;
    default: return Colors.indigo;
  }
}

IconData _projectCardIcon(String? name) {
  switch (name) {
    case 'rocket': return Icons.rocket_launch_outlined;
    case 'code': return Icons.code;
    case 'palette': return Icons.palette_outlined;
    case 'school': return Icons.school_outlined;
    case 'work': return Icons.work_outline;
    case 'star': return Icons.star_outline;
    case 'heart': return Icons.favorite_border;
    case 'home': return Icons.home_outlined;
    case 'campaign': return Icons.campaign_outlined;
    case 'cloud': return Icons.cloud_outlined;
    case 'sports_esports': return Icons.sports_esports_outlined;
    default: return Icons.folder_special_outlined;
  }
}
