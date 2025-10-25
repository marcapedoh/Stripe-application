import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'package:stripe_application/keys.dart';


class AudioBookApp extends StatelessWidget {
  const AudioBookApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AudioBooks Premium',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFF0A0E21),
        useMaterial3: true,
      ),
      home: const AudioBookHomePage(),
    );
  }
}

class AudioBookHomePage extends StatefulWidget {
  const AudioBookHomePage({Key? key}) : super(key: key);

  @override
  State<AudioBookHomePage> createState() => _AudioBookHomePageState();
}

class _AudioBookHomePageState extends State<AudioBookHomePage> with SingleTickerProviderStateMixin {
  bool isPremium = false;
  double amount=9.89;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  final List<AudioBook> audioBooks = [
    AudioBook(
      title: 'The Midnight Library',
      author: 'Matt Haig',
      duration: '8h 30m',
      rating: 4.8,
      imageUrl: 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?w=400',
      isPremium: false,
    ),
    AudioBook(
      title: 'Atomic Habits',
      author: 'James Clear',
      duration: '5h 45m',
      rating: 4.9,
      imageUrl: 'https://images.unsplash.com/photo-1589829085413-56de8ae18c73?w=400',
      isPremium: true,
    ),
    AudioBook(
      title: 'Project Hail Mary',
      author: 'Andy Weir',
      duration: '16h 10m',
      rating: 4.7,
      imageUrl: 'https://images.unsplash.com/photo-1614544048536-0d28caf77f41?w=400',
      isPremium: true,
    ),
    AudioBook(
      title: 'The Psychology of Money',
      author: 'Morgan Housel',
      duration: '6h 15m',
      rating: 4.6,
      imageUrl: 'https://images.unsplash.com/photo-1633158829585-23ba8f7c8caf?w=400',
      isPremium: true,
    ),
    AudioBook(
      title: 'Where the Crawdads Sing',
      author: 'Delia Owens',
      duration: '12h 20m',
      rating: 4.8,
      imageUrl: 'https://images.unsplash.com/photo-1512820790803-83ca734da794?w=400',
      isPremium: false,
    ),
    AudioBook(
      title: 'Sapiens',
      author: 'Yuval Noah Harari',
      duration: '15h 50m',
      rating: 4.9,
      imageUrl: 'https://images.unsplash.com/photo-1491841550275-ad7854e35ca6?w=400',
      isPremium: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handlePremiumSubscription() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _buildSubscriptionSheet(),
    );
  }

  Map<String,dynamic>? intentPaymentData;
  makeIntentForPayment(amount,currency) async{
    try{
      Map<String, dynamic>? paymentInfo={
        "amount":(int.parse(amount) * 100).toString(),
        "currency":currency,
        "payment_method_types[]": "card",
      };

      var responseFromStripeAPI=await http.post(
        Uri.parse("https://api.stripe.com/v1/payment_intents"),
        body: paymentInfo,
        headers: {
          "Authorization":"Bearer $secretKey",
          "Content-Type":"application/x-www-form-urlencoded"
        }
      );

      print("response from API= "+responseFromStripeAPI.body);
      return jsonDecode(responseFromStripeAPI.body);
    }catch(errorMsg,s){
       if(kDebugMode){
         print(s);
       }
       
       print(errorMsg.toString());
    }
  }
  showPaymentSheet() async{

    try{
      await Stripe.instance.presentPaymentSheet().then((value){
        intentPaymentData=null;
      }).onError((errorMsg,sTrace){
        if(kDebugMode){
          print(errorMsg.toString()+sTrace.toString());
        }
      });
    }on StripeException catch(errorMsg) {
      if(kDebugMode) {
        print(errorMsg);
      }

      showDialog(context: context, builder: (c)=>const AlertDialog(
        content: Text("Cancelled"),
      ));
    }catch(errorMsg){
      if(kDebugMode){
        print(errorMsg);
      }

      print(errorMsg.toString());
    }

  }
  paymentSheetInitialization(amount,currency) async{
    try{
      intentPaymentData =await makeIntentForPayment(amount,currency);
      await Stripe.instance.initPaymentSheet(
          paymentSheetParameters: SetupPaymentSheetParameters(
            allowsDelayedPaymentMethods: true,
            paymentIntentClientSecret: intentPaymentData!["client_secret"],
            style: ThemeMode.dark,
            merchantDisplayName: "APEDOH MARC"
          )
      ).then((value){
        print(value);
      });

      showPaymentSheet();
    }catch(errorMsg){
      if(kDebugMode){
        print(errorMsg);
      }
      print(errorMsg.toString());
    }
  }

  Widget _buildSubscriptionSheet() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6B46C1), Color(0xFF9333EA)],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 30),
            const Icon(Icons.workspace_premium, size: 80, color: Colors.amber),
            const SizedBox(height: 20),
            const Text(
              'AudioBooks Premium',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Accès illimité à tous les livres audio',
              style: TextStyle(fontSize: 16, color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            //const SizedBox(height: 10),
            _buildFeatureItem(Icons.library_books, 'Bibliothèque complète illimitée'),
            _buildFeatureItem(Icons.download, 'Téléchargement hors ligne'),
           // _buildFeatureItem(Icons.hd, 'Audio haute qualité'),
            _buildFeatureItem(Icons.block, 'Sans publicité'),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child:  Column(
                children: [
                  Text(
                    '$amount',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'par mois',
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                paymentSheetInitialization(
                  amount.round().toString(),
                  "EUR"
                );
                _activatePremium();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: const Color(0xFF6B46C1),
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 8,
              ),
              child: const Text(
                'S\'abonner maintenant',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Text(
            text,
            style: const TextStyle(fontSize: 16, color: Colors.white),
          ),
        ],
      ),
    );
  }

  void _activatePremium() {
    setState(() {
      isPremium = true;
    });
    _animationController.forward();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ScaleTransition(
        scale: _scaleAnimation,
        child: AlertDialog(
          backgroundColor: const Color(0xFF1E1E2E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6B46C1), Color(0xFF9333EA)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, size: 60, color: Colors.white),
              ),
              const SizedBox(height: 24),
              const Text(
                'Félicitations ! 🎉',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Vous êtes maintenant membre Premium',
                style: TextStyle(fontSize: 16, color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _animationController.reset();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9333EA),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text('Commencer l\'écoute', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 30),
                    if (!isPremium) _buildPremiumBanner(),
                    if (isPremium) _buildPremiumActiveBanner(),
                    const SizedBox(height: 30),
                    const Text(
                      'Recommandations',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
                  childAspectRatio: 0.65,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return _buildAudioBookCard(audioBooks[index]);
                  },
                  childCount: audioBooks.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bonjour 👋',
              style: TextStyle(fontSize: 16, color: Colors.white70),
            ),
            SizedBox(height: 4),
            Text(
              'Que voulez-vous écouter ?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6B46C1), Color(0xFF9333EA)],
            ),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(Icons.person, color: Colors.white, size: 28),
        ),
      ],
    );
  }

  Widget _buildPremiumBanner() {
    return GestureDetector(
      onTap: _handlePremiumSubscription,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6B46C1), Color(0xFF9333EA)],
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9333EA).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(Icons.workspace_premium, color: Colors.amber, size: 32),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Passez à Premium',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Accès illimité à tous les livres audio',
                    style: TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumActiveBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFB800), Color(0xFFFF8A00)],
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFB800).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.stars, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Premium',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.verified, color: Colors.white, size: 20),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  'Profitez de tous vos avantages !',
                  style: TextStyle(fontSize: 14, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioBookCard(AudioBook book) {
    bool canAccess = !book.isPremium || isPremium;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: Image.network(
                  book.imageUrl,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 180,
                      color: const Color(0xFF2A2A3E),
                      child: const Icon(Icons.book, size: 60, color: Colors.white24),
                    );
                  },
                ),
              ),
              if (!canAccess)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    child: const Center(
                      child: Icon(Icons.lock, size: 40, color: Colors.amber),
                    ),
                  ),
                ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        book.rating.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  book.author,
                  style: const TextStyle(fontSize: 13, color: Colors.white60),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 14, color: Colors.white60),
                    const SizedBox(width: 4),
                    Text(
                      book.duration,
                      style: const TextStyle(fontSize: 12, color: Colors.white60),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AudioBook {
  final String title;
  final String author;
  final String duration;
  final double rating;
  final String imageUrl;
  final bool isPremium;

  AudioBook({
    required this.title,
    required this.author,
    required this.duration,
    required this.rating,
    required this.imageUrl,
    required this.isPremium,
  });
}