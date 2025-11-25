import 'package:flutter/material.dart';
import 'package:leafspec/constants.dart';

class FAQPage extends StatefulWidget {
  const FAQPage({super.key});

  @override
  State<FAQPage> createState() => _FAQPageState();
}

class _FAQPageState extends State<FAQPage> {
  final List<FAQItem> faqs = [
    FAQItem(
      question: 'How do I identify a plant?',
      answer:
          'Open the camera in the app and point it at a leaf or plant. Take a clear photo and the app will use AI to identify the plant species. Make sure the image is well-lit for best results.',
    ),
    FAQItem(
      question: 'Can I save my favorite plants?',
      answer:
          'Yes! When you identify a plant, you can tap the heart icon to add it to your favorites. Your favorite plants will be saved in your profile and can be accessed anytime.',
    ),
    FAQItem(
      question: 'What information does LeafSpec provide about plants?',
      answer:
          'LeafSpec provides detailed information including the plant\'s common name, scientific name, family, origin, growing conditions (water, soil, sunlight), maintenance tips, flowering period, and more.',
    ),
    FAQItem(
      question: 'How accurate is the plant identification?',
      answer:
          'Our AI model is trained on thousands of plant species. The accuracy depends on image quality, lighting, and leaf clarity. For best results, ensure good lighting and clear focus on the leaf or plant.',
    ),
    FAQItem(
      question: 'Can I use LeafSpec offline?',
      answer:
          'No, LeafSpec requires an internet connection to process plant identification as it uses cloud-based AI models. Make sure you have a stable connection for best performance.',
    ),
    FAQItem(
      question: 'How do I manage my favorites?',
      answer:
          'Go to your Favorites page from the home tab. Here you can view all your saved plants, remove them from favorites, and view their detailed information.',
    ),
    FAQItem(
      question: 'Is my personal data safe?',
      answer:
          'Yes, your data security is important to us. All personal information is encrypted and stored securely. We do not share your data with third parties.',
    ),
    FAQItem(
      question: 'How often is the plant database updated?',
      answer:
          'We continuously update our plant database with new species and information. Check the app settings for the last database update date.',
    ),
    FAQItem(
      question: 'Can I share plant information with others?',
      answer:
          'Currently, you can screenshot or share plant details manually. We\'re working on adding direct sharing features in future updates.',
    ),
    FAQItem(
      question: 'What should I do if identification is incorrect?',
      answer:
          'If the app identifies a plant incorrectly, you can provide feedback through the app. This helps us improve our AI model. Contact us at support@leafspec.com.',
    ),
  ];

  int? _expandedIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Constants.primaryColor,
        title: const Text(
          'FAQs',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Frequently Asked Questions',
                style: TextStyle(
                  color: Constants.primaryColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: faqs.length,
              itemBuilder: (context, index) {
                final faq = faqs[index];
                final isExpanded = _expandedIndex == index;

                return Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isExpanded ? Constants.lightGreen : Colors.white,
                    border: Border.all(
                      color: Constants.primaryColor.withOpacity(.3),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Theme(
                    data: Theme.of(context)
                        .copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      title: Text(
                        faq.question,
                        style: TextStyle(
                          color: Constants.primaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      onExpansionChanged: (expanded) {
                        setState(() {
                          _expandedIndex = expanded ? index : null;
                        });
                      },
                      iconColor: Constants.primaryColor,
                      collapsedIconColor: Constants.primaryColor,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            faq.answer,
                            style: TextStyle(
                              color: Constants.blackColor,
                              fontSize: 13,
                              height: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class FAQItem {
  final String question;
  final String answer;

  FAQItem({required this.question, required this.answer});
}
