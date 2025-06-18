import 'package:flutter/material.dart';
import 'package:leafspec/models/species.dart';
import 'package:leafspec/constants.dart';
import 'package:leafspec/ui/screens/widgets/network_image.dart';

class DetailPage extends StatelessWidget {
  final Species species;
  const DetailPage({Key? key, required this.species}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Modern App Bar with Image
          SliverAppBar(
            expandedHeight: MediaQuery.of(context).size.height * 0.45,
            pinned: true,
            backgroundColor: Constants.green,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.8),
                child: IconButton(
                  icon:
                      Icon(Icons.arrow_back, color: Constants.black, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'plant-${species.commonName}',
                child: Container(
                  decoration: BoxDecoration(
                    color: Constants.lightGreen,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                    child: networkImageWidget(species.images.full),
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Plant Name and Family Card
                  _buildNameCard(),

                  const SizedBox(height: 20),

                  // Description
                  _buildDescriptionCard(),

                  const SizedBox(height: 20),

                  // Quick Care Info
                  _buildQuickCareCard(),

                  const SizedBox(height: 20),

                  // Care Details
                  _buildCareDetailsCard(),

                  const SizedBox(height: 20),

                  // Additional Information
                  _buildAdditionalInfoCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Modern Name Card
  Widget _buildNameCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Constants.lightGreen, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    species.commonName,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Constants.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    species.family,
                    style: TextStyle(
                      fontSize: 14,
                      color: Constants.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              species.scientificName,
              style: TextStyle(
                fontSize: 18,
                color: Constants.black.withOpacity(0.7),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Modern Description Card
  Widget _buildDescriptionCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Constants.lightGreen, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description_outlined, color: Constants.green),
                const SizedBox(width: 10),
                Text(
                  "About This Plant",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Constants.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              species.description,
              style: TextStyle(
                fontSize: 16,
                color: Constants.black.withOpacity(0.8),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Quick Care Status Card
  Widget _buildQuickCareCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Constants.lightGreen, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle_outline, color: Constants.green),
                const SizedBox(width: 10),
                Text(
                  "Quick Care Guide",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Constants.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildQuickCareItem(
                    Icons.wb_sunny_outlined, "Light", _getLightLevel()),
                _buildQuickCareItem(
                    Icons.water_drop_outlined, "Water", _getWaterLevel()),
                _buildQuickCareItem(
                    Icons.build_outlined, "Care", _getCareLevel()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickCareItem(IconData icon, String label, String level) {
    Color getColorForLevel() {
      switch (level.toLowerCase()) {
        case 'low':
          return Colors.green;
        case 'medium':
          return Colors.orange;
        case 'high':
          return Colors.red;
        default:
          return Constants.green;
      }
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: getColorForLevel().withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: getColorForLevel(),
            size: 28,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          level,
          style: TextStyle(
            fontSize: 12,
            color: getColorForLevel(),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Care Details Card
  Widget _buildCareDetailsCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Constants.lightGreen, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.local_florist, color: Constants.green),
                const SizedBox(width: 10),
                Text(
                  "Plant Care Details",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Constants.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.5,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                _buildCareDetailItem(
                    Icons.wb_sunny, 'Sunlight', species.sunlight.join(', '),
                    color: Constants.yellow),
                _buildCareDetailItem(
                    Icons.water_drop, 'Watering', species.watering,
                    color: Constants.water),
                _buildCareDetailItem(
                    Icons.speed, 'Growth Rate', species.growthRate,
                    color: Constants.growth),
                _buildCareDetailItem(Icons.thermostat, 'Hardiness',
                    'Zone ${species.hardiness.min}-${species.hardiness.max}',
                    color: Constants.hardiness),
                _buildCareDetailItem(
                    Icons.terrain, 'Soil Type', species.soil.join(', '),
                    color: Constants.soilColor),
                _buildCareDetailItem(
                    Icons.cut, 'Pruning', species.pruningMonths.join(', '),
                    color: Constants.maintenance),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCareDetailItem(IconData icon, String label, String value,
      {Color color = Colors.green}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Center(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  color: Constants.black.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Additional Information Card
  Widget _buildAdditionalInfoCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Constants.lightGreen, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Constants.green),
                const SizedBox(width: 10),
                Text(
                  "Additional Information",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Constants.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildExpandableInfoList(),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandableInfoList() {
    List<Map<String, dynamic>> infoSections = [
      {
        'title': 'Origin & Type',
        'items': [
          {
            'icon': Icons.place,
            'label': 'Origin',
            'value': species.origin.join(', '),
            'color': Constants.origin
          },
          {
            'icon': Icons.category,
            'label': 'Type',
            'value': species.type,
            'color': Constants.type
          },
          {
            'icon': Icons.refresh,
            'label': 'Cycle',
            'value': species.cycle,
            'color': Constants.cycle
          },
        ]
      },
      {
        'title': 'Propagation & Growth',
        'items': [
          {
            'icon': Icons.scatter_plot,
            'label': 'Propagation',
            'value': species.propagation.join(', '),
            'color': Constants.propagation
          },
          {
            'icon': Icons.energy_savings_leaf,
            'label': 'Leaf Color',
            'value': species.leafColor.join(', '),
            'color': Constants.leaf
          },
        ]
      },
      {
        'title': 'Flowering',
        'items': [
          {
            'icon': Icons.local_florist,
            'label': 'Flower Color',
            'value': species.flower.color,
            'color': Constants.flower
          },
          {
            'icon': Icons.calendar_month,
            'label': 'Flowering Season',
            'value': species.flower.bloomingSeason,
            'color': Constants.flower
          },
        ]
      },
      {
        'title': 'Tolerances & Concerns',
        'items': [
          {
            'icon': Icons.water,
            'label': 'Drought Tolerant',
            'value': species.droughtTolerant ? 'Yes' : 'No',
            'color': Constants.water
          },
          {
            'icon': Icons.food_bank,
            'label': 'Salt Tolerant',
            'value': species.tolerances.saltTolerant ? 'Yes' : 'No',
            'color': Constants.water
          },
          {
            'icon': Icons.home,
            'label': 'Indoor Suitable',
            'value': species.tolerances.indoor ? 'Yes' : 'No',
            'color': Constants.water
          },
          {
            'icon': Icons.warning,
            'label': 'Invasive',
            'value': species.tolerances.invasive ? 'Yes' : 'No',
            'color': Constants.medical
          },
          {
            'icon': Icons.bug_report,
            'label': 'Pests',
            'value': species.pests.join(', '),
            'color': Constants.pests
          },
          {
            'icon': Icons.medical_services,
            'label': 'Medicinal',
            'value': species.medicinal ? 'Yes' : 'No',
            'color': Constants.medical
          },
        ]
      },
    ];

    return ExpansionPanelList.radio(
      elevation: 0,
      dividerColor: Constants.lightGreen,
      expandedHeaderPadding: EdgeInsets.zero,
      children: infoSections.map((section) {
        return ExpansionPanelRadio(
          value: section['title'],
          headerBuilder: (context, isExpanded) {
            return ListTile(
              title: Text(
                section['title'],
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Constants.green,
                ),
              ),
            );
          },
          body: Column(
            children: (section['items'] as List).map<Widget>((item) {
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Icon(item['icon'], color: item['color'], size: 20),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: Text(
                        item['label'],
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        item['value'],
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 14,
                          color: Constants.black.withOpacity(0.7),
                        ),
                        overflow: TextOverflow.visible,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  // Helper methods to determine care levels
  String _getLightLevel() {
    final lightNeeds = species.sunlight.join().toLowerCase();
    if (lightNeeds.contains('full sun')) return 'High';
    if (lightNeeds.contains('partial')) return 'Medium';
    return 'Low';
  }

  String _getWaterLevel() {
    final waterNeeds = species.watering.toLowerCase();
    if (waterNeeds.contains('frequent') || waterNeeds.contains('high'))
      return 'High';
    if (waterNeeds.contains('average') || waterNeeds.contains('moderate'))
      return 'Medium';
    return 'Low'; // For 'minimum', 'low', etc.
  }

  String _getCareLevel() {
    final careNeeds = species.maintenance.toLowerCase();
    if (careNeeds.contains('high')) return 'High';
    if (careNeeds.contains('moderate') || careNeeds.contains('medium'))
      return 'Medium';
    return 'Low';
  }
}
