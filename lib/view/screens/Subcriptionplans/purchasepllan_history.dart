import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/data/model/response/plan_history_model.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';

import '../../../localization/language_constrants.dart';
import '../../base/custom_app_bar.dart';
import '../Service/colors.dart';
import 'app_token_data.dart';

class PlanHistoryPage extends StatefulWidget {
  const PlanHistoryPage({Key? key}) : super(key: key);

  @override
  State<PlanHistoryPage> createState() => _PlanHistoryPageState();
}

class _PlanHistoryPageState extends State<PlanHistoryPage> {
  var planStatus;

  PlanhistoryModel? planHistoryModel;

  bool isLoading = true;

  @override
  void initState() {
    // TODO: implement initState
    getPlanHistory();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(
          title: getTranslated('Purchase_Plan_History', context),
          isBackButtonExist: true,
        ),
        body: isLoading == true
            ? Center(
                child: CircularProgressIndicator(),
              )
            : planHistoryModel == null ||
                    planHistoryModel!.data == null ||
                    (planHistoryModel!.data!.activePlan == null &&
                        (planHistoryModel!.data!.planHistory == null ||
                            planHistoryModel!.data!.planHistory!.isEmpty))
                ? Center(
                    child: Text(
                      'No Data Found',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : Column(
                    children: [
                      planHistoryModel!.data!.activePlan == null
                          ? Container()
                          : Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: Card(
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15)),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  child: Column(
                                    children: [
                                      ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        title: Text(
                                            "Title : ${planHistoryModel!.data!.activePlan!.title ?? '-'}"),
                                        subtitle: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // SizedBox(
                                            //   height: 5.0,
                                            // ),
                                            // Text(
                                            //     "Description : ${planHistory.plan!.description}"),
                                            SizedBox(
                                              height: 5.0,
                                            ),
                                            Text(
                                                "Expiry Date: ${_day(planHistoryModel!.data!.expireDate)}"),
                                            SizedBox(
                                              height: 5.0,
                                            ),
                                            Text(
                                                "₹ ${planHistoryModel!.data!.activePlan!.amount ?? 0}"),
                                          ],
                                        ),
                                        trailing: Text(
                                          planHistoryModel!.data!.activePlan!
                                                      .status ==
                                                  1
                                              ? "Active"
                                              : "Deactivated",
                                          style: TextStyle(
                                              color: planHistoryModel!.data!
                                                          .activePlan!.status ==
                                                      1
                                                  ? Colors.green
                                                  : Colors.red,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                      Wrap(
                                        children: [
                                          Chip(
                                              backgroundColor: Colors.blue,
                                              label: Text(
                                                "Purchase Date: ${_day(planHistoryModel!.data!.purchaseDate)}",
                                                style: TextStyle(
                                                    color: Colors.white),
                                              )),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ),
                      Text(
                        "History",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Expanded(
                        child: planHistoryModel!.data!.planHistory == null ||
                                planHistoryModel!.data!.planHistory!.isEmpty
                            ? Center(
                                child: Text(
                                  'No Data Found',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 16),
                                ),
                              )
                            : ListView.builder(
                                itemCount:
                                    planHistoryModel!.data!.planHistory!.length,
                                itemBuilder: (BuildContext context, int index) {
                                  PlanHistory planHistory = planHistoryModel!
                                      .data!.planHistory![index];
                                  return listTile(planHistory);
                                },
                              ),
                      ),
                    ],
                  ));
  }

  String _day(DateTime? date) => date?.toString().split(' ').first ?? '-';

  Widget listTile(PlanHistory planHistory) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text("Title : ${planHistory.plan?.title ?? '-'}"),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SizedBox(
                    //   height: 5.0,
                    // ),
                    // Text(
                    //     "Description : ${planHistory.plan!.description}"),
                    SizedBox(
                      height: 5.0,
                    ),
                    Text(
                        "Expiry Date: ${_day(planHistory.expireDate)}"),
                    SizedBox(
                      height: 5.0,
                    ),
                    Text(
                        "₹ ${planHistory.plan?.amount ?? planHistory.amount ?? 0}"),
                  ],
                ),
              ),
              // Wrap(
              //   children: [
              //     Chip(
              //         backgroundColor: AppColor().colorPrimary(),
              //         label: Text(
              //           "Purchase Date: ${planHistory.plan!.createdAt.toString().split(" ")[0]}",
              //           style: TextStyle(color: Colors.white),
              //         )),
              //   ],
              // )
            ],
          ),
        ),
      ),
    );
  }

  getPlanHistory() async {
    try {
      var userId = await MyToken.getUserID();
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.token) ?? '';

      var request = http.MultipartRequest(
          'POST', Uri.parse('${AppConstants.baseUrl}/api/v1/auth/my_plan'));
      request.fields.addAll({'user_id': '$userId'});
      if (token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      http.StreamedResponse response = await request.send();
      if (!mounted) return;

      if (response.statusCode == 200) {
        final str = await response.stream.bytesToString();
        print(str);
        if (!mounted) return;
        var finalResponse = PlanhistoryModel.fromJson(json.decode(str));
        setState(() {
          planHistoryModel = finalResponse;
        });
        log(finalResponse.toString());
        //return PlansModel.fromJson(json.decode(str));
      }
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      print(e);
    }
  }
}
