import 'package:flutter/material.dart';
import '../../core/constants/rewa_data.dart';
import '../../data/models/technician.dart';
import 'service_category_card.dart';

class TechnicianCard extends StatelessWidget {
  final Technician technician;
  final bool isHindi;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onCall;
  final VoidCallback onWhatsApp;

  const TechnicianCard({
    super.key,
    required this.technician,
    required this.isHindi,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onCall,
    required this.onWhatsApp,
  });

  @override
  Widget build(BuildContext context) {
    final style = ServiceCategoryStyle.of(technician.categoryId);
    final skillLabel = RewaData.categoryLabel(technician.categoryId, isHindi);
    final expLabel = isHindi
        ? '${technician.experienceYears} वर्ष अनुभव'
        : '${technician.experienceYears} yrs exp';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: style.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(style.icon, color: style.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            technician.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (technician.isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified,
                            color: Colors.blue,
                            size: 16,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$skillLabel • ${technician.area}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      expLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.indigo.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isHindi ? 'सहेजें' : 'Save',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : Colors.grey.shade600,
                ),
                onPressed: onToggleFavorite,
              ),
              IconButton(
                tooltip: isHindi ? 'कॉल करें' : 'Call',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.call, color: Colors.green),
                onPressed: onCall,
              ),
              IconButton(
                tooltip: 'WhatsApp',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.chat, color: Colors.teal),
                onPressed: onWhatsApp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
