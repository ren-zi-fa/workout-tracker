part of 'share_card.dart';

class _Footer extends StatelessWidget {
  final String profileName;

  const _Footer({required this.profileName});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(height: 1, color: Colors.white.withValues(alpha: 0.2)),
        const SizedBox(height: 10),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Konsisten adalah kunci 💪',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              'oleh $profileName',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.82),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
