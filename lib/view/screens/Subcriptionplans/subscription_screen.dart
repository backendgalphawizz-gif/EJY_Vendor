import 'dart:convert';
import 'dart:developer';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/data/model/response/subscrption_model.dart';
import 'package:sixvalley_vendor_app/helper/razorpay_add_money.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/view/screens/Subcriptionplans/utility_hlepar.dart';
import '../../../localization/language_constrants.dart';
import '../../base/custom_app_bar.dart';
import 'app_token_data.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({Key? key}) : super(key: key);

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  Razorpay _razorpay = Razorpay();
  String? email;
  String? userId;
  String? phone;
  int? price;
  var amounts;
  var planT;
  var planI;

  String planID = '';
  String planeAmount = '';
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // getUserDetails();
    //UNCOMMENT
    Future.delayed(Duration(milliseconds: 200), () {
      return getPlans();
    });
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _razorpay.clear(); //UNCOMMENT
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final height = mediaQuery.size.height;
    final width = mediaQuery.size.width;
    return Scaffold(
        appBar: CustomAppBar(
          title: getTranslated('Subscription', context),
          isBackButtonExist: true,
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: width * 0.040, vertical: height * 0.014),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: height * 0.025),
              Center(
                  child: Image.asset("assets/image/subscription.png",
                      height: height * 0.25)),
              SizedBox(height: height * 0.025),
              const Text(
                "Subscription Plans",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: height * 0.025),
              plansModel == null
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : plansModel!.data == null
                      ? const Center(child: Text("No Data Found"))
                      : SizedBox(
                          height: MediaQuery.of(context).size.height * 0.5,
                          width: MediaQuery.of(context).size.width * 0.8,
                          child: CarouselSlider(
                            options: CarouselOptions(
                              autoPlayInterval: const Duration(seconds: 4),
                              autoPlay: true,
                              aspectRatio: .5,
                              enlargeCenterPage: true,
                              // enlargeStrategy: CenterPageEnlargeStrategy.height,
                            ),
                            items: plansModel!.data!
                                .map<Widget>((item) => Container(
                                      margin: const EdgeInsets.all(5.0),
                                      child: ClipRRect(
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(5.0)),
                                          child: Column(
                                            children: [
                                              Expanded(
                                                child: Card(
                                                  elevation: 5,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            20.0),
                                                  ),
                                                  child: Column(
                                                    children: [
                                                      SizedBox(
                                                          height:
                                                              height * 0.0125),
                                                      item.amount == 0
                                                          ? const SizedBox
                                                              .shrink()
                                                          : Align(
                                                              alignment:
                                                                  Alignment
                                                                      .topRight,
                                                            ),
                                                      const SizedBox(
                                                        height: 20,
                                                      ),
                                                      Text(
                                                        "${item.title}",
                                                        style: const TextStyle(
                                                            fontSize: 18,
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold),
                                                      ),
                                                      const SizedBox(
                                                        height: 20,
                                                      ),
                                                      Text(
                                                        "₹ ${item.amount.toString()}",
                                                        style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 30,
                                                            color: Colors.blue),
                                                      ),
                                                      const SizedBox(
                                                        height: 20,
                                                      ),
                                                      Text(
                                                        "${item.days} Days",
                                                        style: const TextStyle(
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600),
                                                      ),
                                                      SizedBox(
                                                        height: 20,
                                                      ),
                                                      Divider(
                                                        color: Colors.blue,
                                                      ),
                                                      SizedBox(
                                                        height: 10,
                                                      ),
                                                      Row(
                                                        children: [
                                                          SizedBox(
                                                            width: 5,
                                                          ),
                                                          const Icon(
                                                            Icons.check_circle,
                                                            color: Color(
                                                                0xffFF3030),
                                                            size: 20,
                                                          ),
                                                          const SizedBox(
                                                              width: 6),
                                                          Expanded(
                                                            child: Text(
                                                              "Lifetime Survice Support",
                                                              style:
                                                                  const TextStyle(
                                                                color: Colors
                                                                    .black,
                                                                fontSize: 16,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(
                                                          height: 10),
                                                      Row(
                                                        children: [
                                                          SizedBox(
                                                            width: 5,
                                                          ),
                                                          const Icon(
                                                            Icons.check_circle,
                                                            color: Color(
                                                                0xffFF3030),
                                                            size: 18,
                                                          ),
                                                          const SizedBox(
                                                              width: 6),
                                                          Expanded(
                                                            child: Text(
                                                              "User Priority Support",
                                                              style:
                                                                  const TextStyle(
                                                                color: Colors
                                                                    .black,
                                                                fontSize: 16,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(
                                                          height: 10),
                                                      Row(
                                                        children: [
                                                          SizedBox(
                                                            width: 5,
                                                          ),
                                                          const Icon(
                                                            Icons.check_circle,
                                                            color: Color(
                                                                0xffFF3030),
                                                            size: 18,
                                                          ),
                                                          const SizedBox(
                                                              width: 6),
                                                          Expanded(
                                                            child: Text(
                                                              "Basic Plan",
                                                              style:
                                                                  const TextStyle(
                                                                color: Colors
                                                                    .black,
                                                                fontSize: 16,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(
                                                          height: 20),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              (item.amount == 0 ||
                                                      item.amount == "0")
                                                  ? Container()
                                                  : ElevatedButton(
                                                      style: ButtonStyle(
                                                          backgroundColor:
                                                              MaterialStateProperty
                                                                  .all(Colors
                                                                      .blue)),
                                                      onPressed: () async {
                                                        var userId =
                                                            await MyToken
                                                                .getUserID();
                                                        planI =
                                                            item.id.toString();
                                                        if (item.amount == 0 ||
                                                            item.amount ==
                                                                "0") {
                                                          Fluttertoast.showToast(
                                                              msg:
                                                                  "Plan amount is not valid");
                                                        } else {
                                                          planID = item.id
                                                              .toString();
                                                          planeAmount = item
                                                              .amount
                                                              .toString();
                                                          checkOut(item.amount);
                                                        }
                                                      },
                                                      child: Text(
                                                        "Buy Plan",
                                                        style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold),
                                                      ))
                                            ],
                                          )),
                                    ))
                                .toList(),
                          ),
                        ),
            ],
          ),
        ));
  }

  SubscriptionModel? plansModel;

  getPlans() async {
    var request = http.Request(
        'GET',
        Uri.parse(
            '${AppConstants.baseUrl}/api/v1/auth/get_plans'));
    http.StreamedResponse response = await request.send();
    print("sfsfsfs${request}");
    if (response.statusCode == 200) {
      final str = await response.stream.bytesToString();
      print(str);
      var finalResponse = SubscriptionModel.fromJson(json.decode(str));
      setState(() {
        plansModel = finalResponse;
      });
      log(finalResponse.toString());
      //return PlansModel.fromJson(json.decode(str));
    } else {
      return null;
    }
  }

  checkOut(price) {
    final rupees = double.tryParse('$price') ?? 0;
    if (rupees <= 0) {
      UtilityHlepar.getToast("Plan amount is not valid");
      return;
    }
    var options = {
      'key': RazorpayAddMoney.key(context),
      'amount': (rupees * 100).round(),
      'currency': 'INR',
      'name': AppConstants.razorpayMerchantName,
      'description': AppConstants.razorpayMerchantName,
      "image": AppConstants.razorpayLogoUrl,
      // 'prefill': {'contact': userMobile, 'email': userEmail},
    };
    print("OPTIONS ===== $options");
    _razorpay.open(options);
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    purchasePlan(
        planId: planID, txnId: "${response.paymentId}", amount: planeAmount);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print("FAILURE === ${response.message}");
    UtilityHlepar.getToast("Payment Failed");
  }

  void _handleExternalWallet(ExternalWalletResponse response) {}

  Future purchasePlan(
      {required String planId,
      required String txnId,
      required String amount}) async {
    var userIdValue = await MyToken.getUserID();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.token) ?? '';

    String? message;
    bool purchased = false;
    // The payment is already made: when there is no answer, or it is still being
    // verified, send the same payment again. The server never counts it twice.
    for (int attempt = 0; attempt < 3; attempt++) {
      if (attempt > 0) await Future.delayed(const Duration(seconds: 3));
      bool retry = false;
      try {
        final request = http.MultipartRequest('POST',
            Uri.parse('${AppConstants.baseUrl}/api/v1/auth/purchase_plan'));
        request.fields.addAll({
          'user_id': '$userIdValue',
          'plan_id': planId,
          'transaction_id': txnId,
          'amount': amount,
          'remark': 'ok'
        });
        if (token.isNotEmpty) {
          request.headers['Authorization'] = 'Bearer $token';
        }
        final response = await request.send();
        final body = json.decode(await response.stream.bytesToString());
        if (body is Map) {
          message = (body['message'] ?? body['msg'])?.toString();
          purchased = response.statusCode == 200 && body['status'] == true;
          retry = body['pending'] == true;
        }
      } catch (e) {
        log('purchase_plan failed: $e');
        retry = true;
      }
      if (purchased || !retry) break;
    }
    if (purchased) {
      UtilityHlepar.getToast(message ?? "Plan Purchases Successfully!");
      if (mounted) Navigator.pop(context, true);
    } else {
      UtilityHlepar.getToast(
          "${message ?? 'Plan could not be activated. Please contact support.'} (Payment ID: $txnId)");
    }
  }
}
