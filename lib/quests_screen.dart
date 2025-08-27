import 'package:flutter/material.dart';

const Color signatureRed = Color(0xFFBB1010);

class Quest {
  final String id;
  final String title;
  final String description;
  final double progress;
  final String reward;
  final int difficulty;
  final int daysLeft;
  final bool isPremium;
  final String category;
  final int xpReward;
  final String badgeIcon;
  final String objective;
  final int currentProgress;
  final int targetProgress;

  Quest({
    required this.id,
    required this.title,
    required this.description,
    required this.progress,
    required this.reward,
    required this.difficulty,
    required this.daysLeft,
    this.isPremium = false,
    required this.category,
    required this.xpReward,
    required this.badgeIcon,
    required this.objective,
    required this.currentProgress,
    required this.targetProgress,
  });
}

class QuestsScreen extends StatefulWidget {
  const QuestsScreen({super.key});

  @override
  State<QuestsScreen> createState() => _QuestsScreenState();
}

class _QuestsScreenState extends State<QuestsScreen> {
  final List<Quest> _quests = [];
  int _selectedCategory = 0;
  final List<String> _categories = ['All', 'Daily', 'Weekly', 'Achievements'];

  @override
  void initState() {
    super.initState();
    _loadQuests();
  }

  void _loadQuests() {
    setState(() {
      _quests.addAll([
        Quest(
          id: '1',
          title: 'Fast Deliveries',
          description: 'Complete quick deliveries with excellent service',
          progress: 2/5,
          reward: 'EGP 75 + Speed Badge',
          difficulty: 2,
          daysLeft: 3,
          category: 'Weekly',
          xpReward: 250,
          badgeIcon: '⚡',
          objective: 'Complete deliveries under 20 minutes',
          currentProgress: 2,
          targetProgress: 5,
        ),
        Quest(
          id: '2',
          title: 'Perfect Ratings',
          description: 'Maintain 5-star ratings for consecutive deliveries',
          progress: 0.8,
          reward: 'EGP 50 + Star Badge',
          difficulty: 3,
          daysLeft: 1,
          category: 'Daily',
          xpReward: 150,
          badgeIcon: '⭐',
          objective: 'Get 10 five-star ratings',
          currentProgress: 8,
          targetProgress: 10,
        ),
        Quest(
          id: '3',
          title: 'Newbie Challenge',
          description: 'Complete your first 20 deliveries',
          progress: 0.65,
          reward: 'EGP 100 + Rookie Badge',
          difficulty: 1,
          daysLeft: 7,
          isPremium: true,
          category: 'Achievements',
          xpReward: 500,
          badgeIcon: '🆕',
          objective: 'Complete 20 deliveries',
          currentProgress: 13,
          targetProgress: 20,
        ),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredQuests = _selectedCategory == 0
        ? _quests
        : _quests.where((q) => q.category == _categories[_selectedCategory]).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Quests'),
        backgroundColor: signatureRed,
      ),
      body: Column(
        children: [
          _buildCategorySelector(),
          Expanded(
            child: _quests.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredQuests.length,
                    itemBuilder: (context, index) {
                      return _buildQuestCard(filteredQuests[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Container(
      height: 45,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              margin: EdgeInsets.only(right: index == _categories.length - 1 ? 16 : 8),
              decoration: BoxDecoration(
                color: _selectedCategory == index
                    ? signatureRed
                    : Colors.grey[200],
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                _categories[index],
                style: TextStyle(
                  color: _selectedCategory == index ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuestCard(Quest quest) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showQuestDetails(quest),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      quest.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: signatureRed,
                      ),
                    ),
                  ),
                  if (quest.isPremium)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'PREMIUM',
                        style: TextStyle(
                          color: Colors.amber,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                quest.description,
                style: TextStyle(color: Colors.grey[700]),
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(
                  3,
                  (starIndex) => Icon(
                    Icons.star,
                    color: starIndex < quest.difficulty
                        ? signatureRed
                        : Colors.grey[300],
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Stack(
                children: [
                  LinearProgressIndicator(
                    value: quest.progress,
                    backgroundColor: Colors.grey[200],
                    color: signatureRed,
                    minHeight: 15,
                  ),
                  Positioned(
                    right: 0,
                    child: Text(
                      '${quest.currentProgress}/${quest.targetProgress}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: signatureRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        Text(quest.badgeIcon, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 6),
                        Text(
                          quest.reward.split('+').first.trim(),
                          style: TextStyle(
                            color: signatureRed,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${quest.daysLeft} ${quest.daysLeft == 1 ? 'day' : 'days'} left',
                    style: TextStyle(
                      color: quest.daysLeft <= 3 ? Colors.red : Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showQuestDetails(Quest quest) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                quest.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(quest.description),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: signatureRed,
                ),
                child: const Text('Close', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      },
    );
  }
}