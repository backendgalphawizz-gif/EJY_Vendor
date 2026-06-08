// import 'dart:convert';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:sixvalley_vendor_app/view/screens/Service/vendor_service_model.dart';
// import 'package:sizer/sizer.dart';
//
// import 'package:http/http.dart' as http;
//
// import '../../../utill/app_constants.dart';
// import '../Subcriptionplans/app_token_data.dart';
// import '../Subcriptionplans/utility_hlepar.dart';
// import 'AddService.dart';
// import 'RemoveServiceModel.dart';
// import 'alert.dart';
// import 'alert_style.dart';
// import 'colors.dart';
// import 'dialog_button.dart';
// import 'edit_services.dart';
//
// class ManageService extends StatefulWidget {
//   const ManageService({
//     Key? key,
//   }) : super(key: key);
//   // final GetProfileResponse? profileResponse;
//   @override
//   State<ManageService> createState() => _ManageServiceState();
// }
//
// class _ManageServiceState extends State<ManageService> {
//   TextEditingController onpenTime = new TextEditingController();
//   TextEditingController imageC = new TextEditingController();
//   TextEditingController closeTime = new TextEditingController();
//   TextEditingController serviceCharge = new TextEditingController();
//   TextEditingController serviceName = new TextEditingController();
//   TextEditingController serviceIssue = new TextEditingController();
//   TextEditingController descriptionController = new TextEditingController();
//   TextEditingController servicePrice = new TextEditingController();
//   GlobalKey<FormState> _formKey = GlobalKey();
//
//   bool buttonLogin = false;
//   String? selectedCategory, selectSubCategory, selectChildCategory, selectModel;
//   double perMinServiceCharge = 0.0;
//   String? visitingCharge;
//   String? issue;
//   List serviceTypeId = [];
//   List specilizationTypeId = [];
//   String finalCharges = "0";
//   var servicePic;
//   var storeId;
//   DateTime dateTimeSelected = DateTime.now();
//   String showImage = '';
//   String service_price = "";
//   String service_name = "";
//   bool _switchValue = true;
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//
//     Future.delayed(Duration(milliseconds: 200), () {
//       return getVendorAllServices();
//     });
//   }
//
//   Future _refresh() async {
//     await Future.delayed(Duration(milliseconds: 1000));
//     return getVendorAllServices();
//   }
//
//   activeDeactiveService(String serviceid, String status) async {
//     var headers = {
//       'Cookie': 'ci_session=5d20c59aa4198d23adadefd0d956a319531a4aca'
//     };
//     var request = http.MultipartRequest(
//         'POST', Uri.parse('${AppConstants.baseUrl}vendor_service_status'));
//     request.fields
//         .addAll({'service_id': '${serviceid}', 'status': '${status}'});
//
//     request.headers.addAll(headers);
//     print('_________this${request.fields}_______');
//     http.StreamedResponse response = await request.send();
//     var data = jsonDecode("${await response.stream.bytesToString()}");
//     if (response.statusCode == 200) {
//       Fluttertoast.showToast(msg: "${data["msg"]}");
//     } else {
//       print(response.reasonPhrase);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         backgroundColor: Colors.blueAccent,
//         title: Text(
//           "Manage Service",
//           style: TextStyle(
//             color: Colors.white,
//           ),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           Navigator.push(
//               context,
//               MaterialPageRoute(
//                   builder: (context) => AddServicesScreen(
//                       // profileResponse: widget.profileResponse,
//                       ))).then((value) {
//             Future.delayed(Duration(milliseconds: 200), () {
//               return getVendorAllServices();
//             });
//           });
//         },
//         child: Icon(Icons.add),
//         backgroundColor: Colors.blueAccent,
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: RefreshIndicator(
//             onRefresh: _refresh,
//             child: AnimatedContainer(
//               duration: Duration(milliseconds: 1000),
//               curve: Curves.easeInOut,
//               width: 100,
//               // decoration: BoxDecoration(
//               //   gradient: RadialGradient(
//               //     center: Alignment(0.0, -0.5),
//               //     colors: [
//               //       AppColor().colorBg1(),
//               //       AppColor().colorBg1(),
//               //     ],
//               //     radius: 0.8,
//               //   ),
//               // ),
//               padding: MediaQuery.of(context).viewInsets,
//               child: Column(
//                 children: [
//                   // Container(
//                   //   height: 9.92.h,
//                   //   width: 100.w,
//                   //   decoration: BoxDecoration(
//                   //       image: DecorationImage(
//                   //     image: AssetImage(profileBg),
//                   //     fit: BoxFit.fill,
//                   //   )),
//                   //   child: Center(
//                   //     child: Row(
//                   //       crossAxisAlignment: CrossAxisAlignment.center,
//                   //       children: [
//                   //         Container(
//                   //             width: 6.38.w,
//                   //             height: 6.38.w,
//                   //             alignment: Alignment.centerLeft,
//                   //             margin: EdgeInsets.only(left: 7.91.w),
//                   //             child: InkWell(
//                   //                 onTap: () {
//                   //                   Navigator.pop(context);
//                   //                 },
//                   //                 child: Image.asset(
//                   //                   back,
//                   //                   height: 4.0.h,
//                   //                   width: 8.w,
//                   //                 ))),
//                   //         SizedBox(
//                   //           width: 2.08.h,
//                   //         ),
//                   //         Container(
//                   //           width: 65.w,
//                   //           child: text(
//                   //             "Service List",
//                   //             textColor: Color(0xffffffff),
//                   //             fontSize: 14.sp,
//                   //             fontFamily: fontMedium,
//                   //             isCentered: true,
//                   //           ),
//                   //         ),
//                   //       ],
//                   //     ),
//                   //   ),
//                   // ),
//                   SizedBox(
//                     height: 2.02,
//                   ),
//                   vendorServiceModel == null
//                       ? Center(
//                           child: Image.asset(
//                             "images/icons/loader.gif",
//                             // height: 500,
//                           ),
//                         )
//                       : vendorServiceModel!.restaurants!.length == 0
//                           ? Center(child: Text("No service to show"))
//                           : ListView.builder(
//                               shrinkWrap: true,
//                               physics: ClampingScrollPhysics(),
//                               itemCount:
//                                   vendorServiceModel!.restaurants!.length,
//                               itemBuilder: (context, index) {
//                                 return Card(
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(10.0),
//                                   ),
//                                   margin: EdgeInsets.all(10.0),
//                                   child: Column(
//                                     children: [
//                                       ListTile(
//                                         leading: Container(
//                                           width: 100,
//                                           // height: 200,
//                                           child: ClipRRect(
//                                             borderRadius:
//                                                 BorderRadius.circular(10.0),
//                                             child: vendorServiceModel!
//                                                             .restaurants![index]
//                                                             .logo ==
//                                                         "" ||
//                                                     vendorServiceModel!
//                                                         .restaurants![index]
//                                                         .logo!
//                                                         .isEmpty
//                                                 ? Image.asset(
//                                                     "images/antsLogo.png")
//                                                 : Image.network(
//                                                     "${vendorServiceModel!.restaurants![index].logo![0].toString()}",
//                                                     fit: BoxFit.cover,
//                                                     width: 100,
//                                                     height: 200,
//                                                   ),
//                                           ),
//                                         ),
//                                         title: Text(
//                                           "${vendorServiceModel!.restaurants![index].resName}",
//                                           style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               fontSize: 16),
//                                         ),
//                                         subtitle: Column(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             SizedBox(
//                                               height: 8.0,
//                                             ),
//                                             Text(
//                                                 "${vendorServiceModel!.restaurants![index].cName}"),
//                                             SizedBox(
//                                               height: 5.0,
//                                             ),
//                                             Text(
//                                                 "₹ ${vendorServiceModel!.restaurants![index].price}"),
//                                             SizedBox(
//                                               height: 5.0,
//                                             ),
//                                             Row(
//                                               mainAxisAlignment:
//                                                   MainAxisAlignment
//                                                       .spaceBetween,
//                                               children: [
//                                                 // Text.rich(
//                                                 //     TextSpan(children: [
//                                                 //       WidgetSpan(
//                                                 //           child: Icon(
//                                                 //             Icons
//                                                 //                 .watch_later_outlined,
//                                                 //             size: 15,
//                                                 //           )),
//                                                 //       TextSpan(
//                                                 //           text:
//                                                 //           " ${vendorModel.restaurants![index].hours}"),
//                                                 //     ])),
//                                                 Text.rich(TextSpan(children: [
//                                                   WidgetSpan(
//                                                       child: Icon(
//                                                     Icons.star,
//                                                     color: vendorServiceModel!
//                                                                 .restaurants![
//                                                                     index]
//                                                                 .reviewCount! >
//                                                             0
//                                                         ? Colors.yellow
//                                                         : Colors.grey,
//                                                     size: 15,
//                                                   )),
//                                                   TextSpan(
//                                                       text:
//                                                           " ${vendorServiceModel!.restaurants![index].reviewCount}"),
//                                                 ])),
//                                               ],
//                                             ),
//                                             SizedBox(
//                                               height: 5.0,
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                       Divider(
//                                         indent: 15.0,
//                                         endIndent: 15.0,
//                                         thickness: 1.0,
//                                       ),
//                                       Row(
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.spaceAround,
//                                         children: [
//                                           // TextButton.icon(
//                                           //   onPressed: () async {
//                                           //     //print(vendorServiceModel!.restaurants![index].type?.first.service,);
//                                           //     bool result =
//                                           //         await Navigator.push(
//                                           //             context,
//                                           //             MaterialPageRoute(
//                                           //                 builder:
//                                           //                     (context) =>
//                                           //                         EditServices(
//                                           //                           city: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .cityId,
//                                           //                           country: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .countryId,
//                                           //                           state: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .stateId,
//                                           //                           logo: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .logo,
//                                           //                           serviceName: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .resName,
//                                           //                           catId: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .catId,
//                                           //                           serviceCharge: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .price,
//                                           //
//                                           //                           addOntype: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .type,
//                                           //                           //  adddOnservice: vendorServiceModel!.restaurants![index].type?.first.service??"",
//                                           //                           //  hour: vendorServiceModel!.restaurants![index].type!.first.hrly??"",
//                                           //                           //  dayHour: vendorServiceModel!.restaurants![index].type!.first.daysHrs??"",
//                                           //                           // addOnPrice: vendorServiceModel!.restaurants![index].type!.first.priceA??"",
//                                           //                           //   serviceTime: vendorModel.restaurants![index].hours,
//                                           //                           subCatId: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .scatId,
//                                           //                           serviceId: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .resId,
//                                           //                           serviceImage: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .logo,
//                                           //                           subName: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .subCat,
//                                           //                           serviceDescription: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .resDesc,
//                                           //                           childName: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .cName,
//                                           //                           currency: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .baseCurrency,
//                                           //                           servicesOffered: vendorServiceModel!
//                                           //                               .restaurants![
//                                           //                                   index]
//                                           //                               .serviceOffered,
//                                           //                           // experts: vendorModel.restaurants![index].experts,
//                                           //                         )
//                                           //             )
//                                           //         );
//                                           //     if (result == true) {
//                                           //       setState(() {
//                                           //         CircularProgressIndicator();
//                                           //         getVendorAllServices();
//                                           //       });
//                                           //     }
//                                           //   },
//                                           //   icon: Icon(Icons.edit_note_outlined,
//                                           //       size: 18),
//                                           //   label: Text("Edit Service"),
//                                           //   style: TextButton.styleFrom(
//                                           //       foregroundColor: Colors.green,
//                                           //       shape: RoundedRectangleBorder(
//                                           //           borderRadius:
//                                           //               BorderRadius.circular(
//                                           //                   9),
//                                           //           side: BorderSide(
//                                           //               color: Colors.green))),
//                                           // ),
//                                           // TextButton.icon(
//                                           //   onPressed: () async {
//                                           //     Alert(
//                                           //       context: context,
//                                           //       title: "Delete Service",
//                                           //       desc:
//                                           //           "Are you sure you want to delete service?",
//                                           //       style: AlertStyle(
//                                           //         isCloseButton: false,
//                                           //         descStyle: TextStyle(
//                                           //             fontFamily: "MuliRegular",
//                                           //             fontSize: 15),
//                                           //         titleStyle: TextStyle(
//                                           //             fontFamily:
//                                           //                 "MuliRegular"),
//                                           //       ),
//                                           //       buttons: [
//                                           //         DialogButton(
//                                           //           child: Text(
//                                           //             "OK",
//                                           //             style: TextStyle(
//                                           //                 color: Colors.white,
//                                           //                 fontSize: 16,
//                                           //                 fontFamily:
//                                           //                     "MuliRegular"),
//                                           //           ),
//                                           //           onPressed: () async {
//                                           //             RemoveServiceModel?
//                                           //                 removeModel =
//                                           //                 await removeServices(
//                                           //                     vendorServiceModel!
//                                           //                         .restaurants![
//                                           //                             index]
//                                           //                         .resId);
//                                           //             if (removeModel!
//                                           //                     .responseCode ==
//                                           //                 "1") {
//                                           //               UtilityHlepar.getToast(
//                                           //                   "Service Deleted Successfully!");
//                                           //               setState(() {
//                                           //                 CircularProgressIndicator();
//                                           //                 getVendorAllServices();
//                                           //               });
//                                           //               Navigator.pop(context);
//                                           //             }
//                                           //           },
//                                           //           color: AppColor.PrimaryDark,
//                                           //         ),
//                                           //         DialogButton(
//                                           //           child: Text(
//                                           //             "Cancel",
//                                           //             style: TextStyle(
//                                           //                 color: Colors.white,
//                                           //                 fontSize: 16,
//                                           //                 fontFamily:
//                                           //                     "MuliRegular"),
//                                           //           ),
//                                           //           onPressed: () {
//                                           //             Navigator.of(context,
//                                           //                     rootNavigator:
//                                           //                         true)
//                                           //                 .pop();
//                                           //           },
//                                           //           color: AppColor.PrimaryDark,
//                                           //         ),
//                                           //       ],
//                                           //     ).show();
//                                           //   },
//                                           //
//                                           //   // onPressed: () async {
//                                           //   //   RemoveServiceModel?
//                                           //   //   removeModel = await removeServices(
//                                           //   //       vendorServiceModel!
//                                           //   //           .restaurants![index].resId);
//                                           //   //   if (removeModel!.responseCode == "1") {
//                                           //   //     UtilityHlepar.getToast(
//                                           //   //         "Service Deleted Successfully!");
//                                           //   //     setState(() {
//                                           //   //       CircularProgressIndicator();
//                                           //   //       getVendorAllServices();
//                                           //   //     });
//                                           //   //   }
//                                           //   // },
//                                           //   icon: Icon(Icons.delete_rounded,
//                                           //       size: 18),
//                                           //   label: Text("Delete"),
//                                           //   style: TextButton.styleFrom(
//                                           //       foregroundColor:
//                                           //           AppColor.PrimaryDark,
//                                           //       shape: RoundedRectangleBorder(
//                                           //           borderRadius:
//                                           //               BorderRadius.circular(
//                                           //                   9),
//                                           //           side: BorderSide(
//                                           //               color: AppColor
//                                           //                   .PrimaryDark))),
//                                           // ),
//                                         ],
//                                       ),
//                                       Padding(
//                                         padding: const EdgeInsets.symmetric(
//                                             horizontal: 20),
//                                         child: Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.spaceBetween,
//                                           children: [
//                                             CupertinoSwitch(
//                                               // thumbColor: Colors.red,
//                                               trackColor: Colors.red,
//                                               value: enablelist[index] == "0"
//                                                   ? false
//                                                   : true,
//
//                                               onChanged: (value) async {
//                                                 enablelist[index] =
//                                                     value == true ? "1" : "0";
//                                                 setState(() {});
//                                                 activeDeactiveService(
//                                                     "${vendorServiceModel?.restaurants?[index].resId}",
//                                                     "${enablelist[index]}");
//                                                 getVendorAllServices();
//                                               },
//                                             ),
//                                             Row(
//                                               children: [
//                                                 Icon(Icons.location_on_rounded),
//                                                 Text(
//                                                   "${vendorServiceModel?.restaurants?[index].cityName}",
//                                                   maxLines: 1,
//                                                 )
//                                               ],
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                       SizedBox(
//                                         height: 10,
//                                       ),
//                                     ],
//                                   ),
//                                 );
//                               },
//                             ),
//                   // FutureBuilder(
//                   //     future: getVendorAllServices(),
//                   //     builder: (BuildContext context, AsyncSnapshot snapshot) {
//                   //       VendorServiceModel vendorModel = snapshot.data;
//                   //       //print("checking error ${snapshot.hasError} and ${snapshot.error}");
//                   //       if (snapshot.hasData) {
//                   //         return vendorModel.status == 1
//                   //             ? Container(
//                   //           child: ListView.builder(
//                   //             shrinkWrap: true,
//                   //             physics: ClampingScrollPhysics(),
//                   //             itemCount: vendorModel.restaurants!.length,
//                   //             itemBuilder: (context, index) {
//                   //               return Card(
//                   //                 shape: RoundedRectangleBorder(
//                   //                   borderRadius:
//                   //                   BorderRadius.circular(10.0),
//                   //                 ),
//                   //                 margin: EdgeInsets.all(10.0),
//                   //                 child: Column(
//                   //                   children: [
//                   //                     ListTile(
//                   //                       leading: Container(
//                   //                         width: 100,
//                   //                         // height: 200,
//                   //                         child: ClipRRect(
//                   //                           borderRadius:
//                   //                           BorderRadius.circular(10.0),
//                   //                           child: vendorModel.restaurants![index].logo == ""
//                   //                               ? Image.asset(
//                   //                               "images/Placeholder.png")
//                   //                               : Image.network(
//                   //                             "${vendorModel.restaurants![index].logo![0].toString()}",
//                   //                             fit: BoxFit.cover,
//                   //                             width: 100,
//                   //                             height: 200,
//                   //                           ),
//                   //                         ),
//                   //                       ),
//                   //                       title: Text(
//                   //                         "${vendorModel.restaurants![index].resName}",
//                   //                         style: TextStyle(
//                   //                             fontWeight: FontWeight.bold,
//                   //                             fontSize: 16),
//                   //                       ),
//                   //                       subtitle: Column(
//                   //                         crossAxisAlignment:
//                   //                         CrossAxisAlignment.start,
//                   //                         children: [
//                   //                           SizedBox(
//                   //                             height: 8.0,
//                   //                           ),
//                   //                           Text(
//                   //                               "${vendorModel.restaurants![index].cName}"),
//                   //                           SizedBox(
//                   //                             height: 5.0,
//                   //                           ),
//                   //                           Text(
//                   //                               "₹ ${vendorModel.restaurants![index].price}"),
//                   //                           SizedBox(
//                   //                             height: 5.0,
//                   //                           ),
//                   //                           Row(
//                   //                             mainAxisAlignment:
//                   //                             MainAxisAlignment
//                   //                                 .spaceBetween,
//                   //                             children: [
//                   //                               // Text.rich(
//                   //                               //     TextSpan(children: [
//                   //                               //       WidgetSpan(
//                   //                               //           child: Icon(
//                   //                               //             Icons
//                   //                               //                 .watch_later_outlined,
//                   //                               //             size: 15,
//                   //                               //           )),
//                   //                               //       TextSpan(
//                   //                               //           text:
//                   //                               //           " ${vendorModel.restaurants![index].hours}"),
//                   //                               //     ])),
//                   //                               Text.rich(
//                   //                                   TextSpan(children: [
//                   //                                     WidgetSpan(
//                   //                                         child: Icon(
//                   //                                           Icons.star,
//                   //                                           color: Colors.yellow,
//                   //                                           size: 15,
//                   //                                         )),
//                   //                                     TextSpan(text:
//                   //                                     " ${vendorModel.restaurants![index].reviewCount}"),
//                   //                                   ])),
//                   //                             ],
//                   //                           ),
//                   //                           SizedBox(
//                   //                             height: 5.0,
//                   //                           ),
//                   //                         ],
//                   //                       ),
//                   //                     ),
//                   //                     Divider(
//                   //                       indent: 15.0,
//                   //                       endIndent: 15.0,
//                   //                       thickness: 1.0,
//                   //                     ),
//                   //                     Row(
//                   //                       mainAxisAlignment:
//                   //                       MainAxisAlignment.spaceAround,
//                   //                       children: [
//                   //                         TextButton.icon(
//                   //                           onPressed: () async{
//                   //                             bool result = await Navigator.push(
//                   //                                 context,
//                   //                                 MaterialPageRoute(
//                   //                                     builder: (context) => EditServices(
//                   //                                       city: vendorModel.restaurants![index].cityId,
//                   //                                       country: vendorModel.restaurants![index].countryId,
//                   //                                       state: vendorModel.restaurants![index].stateId,
//                   //                                       logo: vendorModel.restaurants![index].logo,
//                   //                                       serviceName: vendorModel.restaurants![index].resName,
//                   //                                       catId: vendorModel.restaurants![index].catId,
//                   //                                       serviceCharge: vendorModel.restaurants![index].price,
//                   //                                       // serviceTime: vendorModel.restaurants![index].hours,
//                   //                                       subCatId: vendorModel.restaurants![index].scatId,
//                   //                                       serviceId: vendorModel.restaurants![index].resId,
//                   //                                       serviceImage: vendorModel.restaurants![index].logo,
//                   //                                       subName: vendorModel.restaurants![index].subCat,
//                   //                                       serviceDescription: vendorModel.restaurants![index].resDesc,
//                   //                                       childName: vendorModel.restaurants![index].cName,
//                   //                                       // experts: vendorModel.restaurants![index].experts,
//                   //                                     )));
//                   //                             if(result == true){
//                   //                               setState(() {
//                   //                                 CircularProgressIndicator();
//                   //                                 getVendorAllServices();
//                   //                               });
//                   //                             }
//                   //                           },
//                   //                           icon: Icon(
//                   //                               Icons.edit_note_outlined,
//                   //                               size: 18),
//                   //                           label: Text("Edit Service"),
//                   //                           style: TextButton.styleFrom(
//                   //                               primary: AppColor()
//                   //                                   .colorPrimaryDark()),
//                   //                         ),
//                   //                         TextButton.icon(
//                   //                           onPressed: () async {
//                   //                             RemoveServiceModel?
//                   //                             removeModel =
//                   //                             await removeServices(
//                   //                                 vendorModel
//                   //                                     .restaurants![index].resId);
//                   //                             if (removeModel!.responseCode == "1") {
//                   //                               UtilityHlepar.getToast(
//                   //                                   "Service Deleted Successfully!");
//                   //                               setState(() {
//                   //                                 CircularProgressIndicator();
//                   //                                 getVendorAllServices();
//                   //                               });
//                   //                             }
//                   //                           },
//                   //                           icon: Icon(Icons.delete_rounded,
//                   //                               size: 18),
//                   //                           label: Text("Delete"),
//                   //                           style: TextButton.styleFrom(
//                   //                               primary: Colors.green),
//                   //                         ),
//                   //                       ],
//                   //                     ),
//                   //                   ],
//                   //                 ),
//                   //               );
//                   //             },
//                   //           ),
//                   //         )
//                   //             : Container(
//                   //           height: MediaQuery.of(context).size.height/1.5,
//                   //               child: Center(
//                   //           child: Text("No Services Found"),
//                   //         ),
//                   //             );
//                   //       } else if (snapshot.hasError) {
//                   //         return Icon(Icons.error_outline);
//                   //       } else {
//                   //         return Container(
//                   //             height: MediaQuery.of(context).size.height/1.5,
//                   //             child: Center(child: Image.asset("images/icons/loader.gif")));
//                   //       }
//                   //     }),
//                   SizedBox(
//                     height: 4.02,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   VendorServiceModel? vendorServiceModel;
//   List enablelist = [];
//
//   Future getVendorAllServices() async {
//     // var userId = await MyToken.getUserID();
//     // print("usre id here ${userId}");
//     // var request = http.MultipartRequest('POST', Uri.parse('${Apipath.BASH_URL}get_cat_res'));
//     // request.fields.addAll({
//     //   'vid': '$userId'
//     // });
//     //
//     // http.StreamedResponse response = await request.send();
//     //       print("chcking response code ${response.statusCode}");
//     // if (response.statusCode == 200) {
//     //   final str = await response.stream.bytesToString();
//     //   return VendorServiceModel.fromJson(json.decode(str));
//     // }
//     // else {
//     //   return null;
//     // }
//     var userId = await MyToken.getUserID();
//     var headers = {
//       'Cookie': 'ci_session=a0fad83c35b72f9b6b96e4fc773d876b8d6ca021'
//     };
//     var request = http.MultipartRequest(
//         'POST', Uri.parse(AppConstants.baseUrl + 'get_cat_res'));
//     request.fields.addAll({'vid': '${userId}', 'type': "vendor"});
//     print("checking api with parameter here ${request.fields} and $request");
//     request.headers.addAll(headers);
//     http.StreamedResponse response = await request.send();
//     if (response.statusCode == 200) {
//       var finalResult = await response.stream.bytesToString();
//       //return VendorServiceModel.fromJson(json.decode(finalResult));
//       final jsonResult = VendorServiceModel.fromJson(json.decode(finalResult));
//       if (jsonResult.restaurants?.isNotEmpty ?? false) {
//         for (int i = 0; i < jsonResult.restaurants!.length; i++) {
//           enablelist.add("${jsonResult.restaurants?[i].status}");
//           print("${jsonResult.restaurants?[i].status}");
//         }
//       }
//       setState(() {
//         vendorServiceModel = jsonResult;
//       });
//     } else {
//       print(response.reasonPhrase);
//     }
//   }
//
//   Future<RemoveServiceModel?> removeServices(id) async {
//     var request = http.MultipartRequest(
//         'POST', Uri.parse('${AppConstants.baseUrl}delete_restaurant'));
//     request.fields.addAll({'id': '$id'});
//
//     http.StreamedResponse response = await request.send();
//
//     if (response.statusCode == 200) {
//       final str = await response.stream.bytesToString();
//       return RemoveServiceModel.fromJson(json.decode(str));
//     } else {
//       return null;
//     }
//   }
// }
// import 'package:flutter/material.dart';

// import 'AddService.dart';

// class ManageServicesScreen extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.blueAccent,
//         title: const Text('Manage Services'),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Card(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(8.0),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(8.0),
//                       child: Image.network(
//                         'https://via.placeholder.com/80', // Replace with actual image URL
//                         height: 80,
//                         width: 80,
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           const Text(
//                             '123 service',
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           const Text(
//                             'Photographers',
//                             style: TextStyle(
//                               color: Colors.grey,
//                               fontSize: 14,
//                             ),
//                           ),
//                           const SizedBox(height: 4),
//                           const Text(
//                             '₹ 1000',
//                             style: TextStyle(
//                               fontSize: 14,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.green,
//                             ),
//                           ),
//                           const SizedBox(height: 4),
//                           Row(
//                             children: const [
//                               Icon(Icons.star, size: 16, color: Colors.grey),
//                               SizedBox(width: 4),
//                               Text(
//                                 '0',
//                                 style: TextStyle(fontSize: 14),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 // Edit and Delete Buttons
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     ElevatedButton.icon(
//                       onPressed: () {
//                         // Add your Edit action here
//                       },
//                       icon: const Icon(Icons.edit, color: Colors.green),
//                       label: const Text(
//                         'Edit Service',
//                         style: TextStyle(color: Colors.green),
//                       ),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.white,
//                         side: const BorderSide(color: Colors.green),
//                       ),
//                     ),
//                     ElevatedButton.icon(
//                       onPressed: () {
//                         // Add your Delete action here
//                       },
//                       icon: const Icon(Icons.delete, color: Colors.red),
//                       label: const Text(
//                         'Delete',
//                         style: TextStyle(color: Colors.red),
//                       ),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.white,
//                         side: const BorderSide(color: Colors.red),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 // Toggle and Location
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Switch(
//                       value: true, // Replace with your logic
//                       onChanged: (bool value) {
//                         // Add your toggle logic here
//                       },
//                       activeColor: Colors.green,
//                     ),
//                     Row(
//                       children: const [
//                         Icon(Icons.location_on, color: Colors.black54),
//                         SizedBox(width: 4),
//                         Text(
//                           'Pune',
//                           style: TextStyle(fontSize: 14),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (context) => AddServicesScreen()),
//           );
//         },
//         backgroundColor: Colors.blueAccent,
//         child: const Icon(Icons.add, color: Colors.white),
//       ),
//     );
//   }
// }

// void main() {
//   runApp(MaterialApp(
//     debugShowCheckedModeBanner: false,
//     home: ManageServicesScreen(),
//   ));
// }

import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/manage_service_model.dart';
import 'package:sixvalley_vendor_app/helper/price_converter.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/AddService.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/RemoveServiceModel.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/colors.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/dialog_button.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/editService.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/service_order_summary_widget.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/vendor_service_model.dart';
import 'package:sixvalley_vendor_app/view/screens/Subcriptionplans/app_token_data.dart';
import 'package:sixvalley_vendor_app/view/screens/Subcriptionplans/utility_hlepar.dart';
import 'package:sizer/sizer.dart';
import 'package:http/http.dart' as http;
import '../../../localization/language_constrants.dart';
import '../../base/custom_app_bar.dart';
import 'edit_services.dart';

class ManageServicesScreen extends StatefulWidget {
  const ManageServicesScreen({
    Key? key,
    //this.profileResponse
  }) : super(key: key);
  // final GetProfileResponse? profileResponse;
  @override
  State<ManageServicesScreen> createState() => _ManageServicesScreenState();
}

class _ManageServicesScreenState extends State<ManageServicesScreen> {
  TextEditingController onpenTime = new TextEditingController();
  TextEditingController imageC = new TextEditingController();
  TextEditingController closeTime = new TextEditingController();
  TextEditingController serviceCharge = new TextEditingController();
  TextEditingController serviceName = new TextEditingController();
  TextEditingController serviceIssue = new TextEditingController();
  TextEditingController descriptionController = new TextEditingController();
  TextEditingController servicePrice = new TextEditingController();
  GlobalKey<FormState> _formKey = GlobalKey();

  bool buttonLogin = false;
  String? selectedCategory, selectSubCategory, selectChildCategory, selectModel;
  double perMinServiceCharge = 0.0;
  String? visitingCharge;
  String? issue;
  List serviceTypeId = [];
  List specilizationTypeId = [];
  String finalCharges = "0";
  var servicePic;
  var storeId;
  DateTime dateTimeSelected = DateTime.now();
  String showImage = '';
  String service_price = "";
  String service_name = "";
  bool _switchValue = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    Future.delayed(Duration(milliseconds: 200), () {
      return getServiceList();
    });
  }

  Future _refresh() async {
    await Future.delayed(Duration(milliseconds: 1000));
    return getServiceList();
  }

  String? _serviceImageUrl(ManageServiceModel service) {
    final path = service.primaryImagePath;
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final base = Provider.of<SplashProvider>(context, listen: false)
        .baseUrls
        ?.productImageUrl;
    if (base == null || base.isEmpty) return path;
    final cleanBase =
        base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$cleanBase/$cleanPath';
  }

  Widget _buildServiceHeader(ManageServiceModel service) {
    final imageUrl = _serviceImageUrl(service);
    final description = service.plainDetails;
    final hasDiscount = (service.discount ?? 0) > 0;
    final screenWidth = MediaQuery.of(context).size.width;
    final imageSize = (screenWidth * 0.24).clamp(72.0, 96.0);

    Widget buildImage() {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: imageSize,
          height: imageSize,
          child: imageUrl != null
              ? CustomImage(
                  image: imageUrl,
                  width: imageSize,
                  height: imageSize,
                  fit: BoxFit.cover,
                  placeholder: Images.placeholderImage,
                )
              : Image.asset(
                  Images.placeholderImage,
                  width: imageSize,
                  height: imageSize,
                  fit: BoxFit.cover,
                ),
        ),
      );
    }

    Widget buildTitleRow() {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              service.name ?? 'Service',
              style: robotoMedium.copyWith(
                fontSize: Dimensions.fontSizeLarge,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          if (_serviceRatingLabel(service) != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 14),
                  const SizedBox(width: 2),
                  Text(
                    _serviceRatingLabel(service)!,
                    style: robotoRegular.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
        ],
      );
    }

    Widget buildMetaInfo() {
      final price = service.displayPrice;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (price != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.currency_rupee_sharp,
                  size: 16,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 4),
                Text(
                  '${getTranslated('price', context) ?? 'Price'}: ',
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: Theme.of(context).hintColor,
                  ),
                ),
                Text(
                  PriceConverter.convertPrice(
                    context,
                    price,
                    discount: hasDiscount ? service.discount?.toDouble() : null,
                    discountType:
                        hasDiscount ? service.discountType?.toString() : null,
                  ),
                  style: robotoMedium.copyWith(
                    color: Theme.of(context).primaryColor,
                    fontSize: Dimensions.fontSizeDefault,
                  ),
                ),
                if (hasDiscount) ...[
                  const SizedBox(width: 6),
                  Text(
                    PriceConverter.convertPrice(context, price),
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: Theme.of(context).hintColor,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      );
    }

    return Padding(
      padding: EdgeInsets.all(
        screenWidth < 400 ? Dimensions.paddingSizeSmall : 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildImage(),
              SizedBox(width: screenWidth < 400 ? 10 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildTitleRow(),
                    buildMetaInfo(),
                  ],
                ),
              ),
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${getTranslated('description', context) ?? 'Description'} : ',
                  style: robotoMedium.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                  ),
                ),
                Expanded(
                  child: _ExpandableServiceDescription(text: description),
                ),
              ],
            ),
          ],
          if (hasDiscount) ...[
            const SizedBox(height: 6),
            Text(
              '${getTranslated('discount', context) ?? 'Discount'}: '
              '${service.discount}${service.discountType == 'percent' ? '%' : ''} '
              '(${service.discountType ?? ''})',
              style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
          const SizedBox(height: Dimensions.paddingSizeDefault),
          // ServiceOrderSummaryWidget(
          //   summary: service.orderSummaryPreview,
          //   showCoupon: false,
          // ),
        ],
      ),
    );
  }

  String? _serviceRatingLabel(ManageServiceModel service) {
    final ratings = service.rating;
    if (ratings != null && ratings.isNotEmpty) {
      final item = ratings.first;
      if (item is num) {
        return item.toStringAsFixed(1);
      }
      if (item is Map) {
        final avg = item['average'] ?? item['rating'];
        if (avg != null && avg.toString().isNotEmpty) {
          return avg.toString();
        }
      }
    }
    if ((service.reviewsCount ?? 0) > 0) {
      return '${service.reviewsCount}';
    }
    return null;
  }

  activeDeactiveService(String serviceid, String status) async {
    var headers = {
      'Cookie': 'ci_session=5d20c59aa4198d23adadefd0d956a319531a4aca'
    };
    var request = http.MultipartRequest(
        'POST', Uri.parse('${AppConstants.baseUrl}vendor_service_status'));
    request.fields
        .addAll({'service_id': '${serviceid}', 'status': '${status}'});

    request.headers.addAll(headers);
    print('_________this${request.fields}_______');
    http.StreamedResponse response = await request.send();
    var data = jsonDecode("${await response.stream.bytesToString()}");
    if (response.statusCode == 200) {
      Fluttertoast.showToast(msg: "${data["msg"]}");
    } else {
      print(response.reasonPhrase);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: getTranslated('Manage_Services', context),
        isBackButtonExist: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // ! uncomment
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => AddServices(
                      // profileResponse: widget.profileResponse,
                      ))).then((value) {
            Future.delayed(Duration(milliseconds: 200), () {
              return getServiceList();
            });
          });
        },
        child: Icon(Icons.add, color: Colors.white),
        backgroundColor: Color(0xffFF3030),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: AnimatedContainer(
              duration: Duration(milliseconds: 1000),
              curve: Curves.easeInOut,
              width: 100.w,
              // decoration: BoxDecoration(
              //   gradient: RadialGradient(
              //     center: Alignment(0.0, -0.5),
              //     colors: [
              //       AppColor().colorBg1(),
              //       AppColor().colorBg1(),
              //     ],
              //     radius: 0.8,
              //   ),
              // ),
              padding: MediaQuery.of(context).viewInsets,
              child: Column(
                children: [
                  // Container(
                  //   height: 9.92.h,
                  //   width: 100.w,
                  //   decoration: BoxDecoration(
                  //       image: DecorationImage(
                  //     image: AssetImage(profileBg),
                  //     fit: BoxFit.fill,
                  //   )),
                  //   child: Center(
                  //     child: Row(
                  //       crossAxisAlignment: CrossAxisAlignment.center,
                  //       children: [
                  //         Container(
                  //             width: 6.38.w,
                  //             height: 6.38.w,
                  //             alignment: Alignment.centerLeft,
                  //             margin: EdgeInsets.only(left: 7.91.w),
                  //             child: InkWell(
                  //                 onTap: () {
                  //                   Navigator.pop(context);
                  //                 },
                  //                 child: Image.asset(
                  //                   back,
                  //                   height: 4.0.h,
                  //                   width: 8.w,
                  //                 ))),
                  //         SizedBox(
                  //           width: 2.08.h,
                  //         ),
                  //         Container(
                  //           width: 65.w,
                  //           child: text(
                  //             "Service List",
                  //             textColor: Color(0xffffffff),
                  //             fontSize: 14.sp,
                  //             fontFamily: fontMedium,
                  //             isCentered: true,
                  //           ),
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                  SizedBox(
                    height: 2.02.h,
                  ),
                  isLoading == true
                      ? Center(child: CircularProgressIndicator())
                      : manageServiceList.length == 0
                          ? Center(child: Text("No service to show"))
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: manageServiceList.length,
                              itemBuilder: (context, index) {
                                return Card(
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  child: Column(
                                    children: [
                                      _buildServiceHeader(
                                          manageServiceList[index]),
                                      Divider(
                                        height: 1,
                                        indent: 15.0,
                                        endIndent: 15.0,
                                        thickness: 1.0,
                                      ),
                                      TextButton.icon(
                                        onPressed: () async {
                                          fromTime = null;
                                          toTime = null;
                                          _showTimeSlotPopup(context,
                                              manageServiceModel:
                                                  manageServiceList[index],
                                              isEdit: false);
                                          //print(vendorServiceModel!.restaurants![index].type?.first.service,);

                                          //!uncomment
                                          // bool result = await Navigator.push(
                                          //     context,
                                          //     MaterialPageRoute(
                                          //         builder: (context) =>
                                          //             EditServicePage(
                                          //               manageServiceModel:
                                          //                   manageServiceList[
                                          //                       index],
                                          //             )));

                                          // getServiceList();
                                        },
                                        icon: Icon(Icons.add, size: 18),
                                        label: Text("Add Time Slot"),
                                      ),
                                      manageServiceList[index].timeSlots ==
                                                  null ||
                                              manageServiceList[index]
                                                      .timeSlots!
                                                      .length ==
                                                  0
                                          ? Container()
                                          : ListView.separated(
                                              shrinkWrap: true,
                                              physics:
                                                  NeverScrollableScrollPhysics(),
                                              itemCount:
                                                  manageServiceList[index]
                                                      .timeSlots!
                                                      .length,
                                              separatorBuilder:
                                                  (context, index) {
                                                return SizedBox(
                                                  height: 5,
                                                );
                                              },
                                              itemBuilder: (context, i) {
                                                TimeSlot timeSlot =
                                                    manageServiceList[index]
                                                            .timeSlots![i] ??
                                                        TimeSlot();

                                                return Container(
                                                  margin: EdgeInsets.symmetric(
                                                      horizontal: 20),
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                      border: Border.all(
                                                          color: Colors.grey)),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text(
                                                              " From : ${_formatDisplayTime(timeSlot.fromTime)}"),
                                                          Text(
                                                              " To : ${_formatDisplayTime(timeSlot.toTime)}"),
                                                        ],
                                                      ),
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .end,
                                                        children: [
                                                          IconButton(
                                                              onPressed: () {
                                                                fromTime =
                                                                    _parseTimeString(
                                                                        timeSlot
                                                                            .fromTime);
                                                                toTime =
                                                                    _parseTimeString(
                                                                        timeSlot
                                                                            .toTime);
                                                                _showTimeSlotPopup(
                                                                    context,
                                                                    manageServiceModel:
                                                                        manageServiceList[
                                                                            index],
                                                                    isEdit:
                                                                        true,
                                                                    timeSlot:
                                                                        timeSlot);
                                                              },
                                                              icon: Icon(
                                                                Icons.edit,
                                                                color: Colors
                                                                    .green,
                                                              )),
                                                          IconButton(
                                                              onPressed: () {
                                                                deleteTimeSlot(
                                                                    timeSlot.id
                                                                            .toString() ??
                                                                        '');
                                                              },
                                                              icon: Icon(
                                                                Icons.delete,
                                                                color:
                                                                    Colors.red,
                                                              ))
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            ),
                                      Divider(
                                        indent: 15.0,
                                        endIndent: 15.0,
                                        thickness: 1.0,
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          TextButton.icon(
                                            onPressed: () async {
                                              //print(vendorServiceModel!.restaurants![index].type?.first.service,);

                                              //!uncomment
                                              bool result =
                                                  await Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                          builder: (context) =>
                                                              EditServicePage(
                                                                manageServiceModel:
                                                                    manageServiceList[
                                                                        index],
                                                              )));

                                              getServiceList();
                                            },
                                            icon: Icon(Icons.edit_note_outlined,
                                                size: 18),
                                            label: Text("Edit Service"),
                                          ),
                                          TextButton.icon(
                                            onPressed: () async {
                                              showDialog(
                                                context: context,
                                                builder: (context) {
                                                  return AlertDialog(
                                                    title: Column(
                                                      children: const [
                                                        Text(
                                                          "Delete Service",
                                                          style: TextStyle(
                                                              fontSize: 16),
                                                        ),
                                                        Text(
                                                          "Are you sure you want to delete service?",
                                                          style: TextStyle(
                                                              fontSize: 16),
                                                        ),
                                                      ],
                                                    ),
                                                    // :
                                                    //       "Are you sure you want to delete service?",

                                                    actions: [
                                                      DialogButton(
                                                        onPressed: () async {
                                                          // // ! uncomment
                                                          // //  RemoveServiceModel?
                                                          var removeModel =
                                                              await removeService(
                                                                  manageServiceList[
                                                                              index]
                                                                          .id
                                                                          .toString() ??
                                                                      '');

                                                          // if (removeModel!
                                                          //         .responseCode ==
                                                          //     "1") {
                                                          //   UtilityHlepar.getToast(
                                                          //       "Service Deleted Successfully!");
                                                          //   setState(() {
                                                          //     CircularProgressIndicator();
                                                          //     getVendorAllServices();
                                                          //   });
                                                          //   Navigator.pop(
                                                          //       context);
                                                          // }
                                                        },
                                                        child: const Text(
                                                          "OK",
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontSize: 16,
                                                              fontFamily:
                                                                  "MuliRegular"),
                                                        ),
                                                      ),
                                                      DialogButton(
                                                        child: Text(
                                                          "Cancel",
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontSize: 16,
                                                              fontFamily:
                                                                  "MuliRegular"),
                                                        ),
                                                        onPressed: () {
                                                          Navigator.of(context,
                                                                  rootNavigator:
                                                                      true)
                                                              .pop();
                                                        },
                                                      ),
                                                    ],
                                                  );
                                                },
                                              );
                                              //!Uncomment
                                            },

                                            // onPressed: () async {
                                            //   RemoveServiceModel?
                                            //   removeModel = await removeServices(
                                            //       vendorServiceModel!
                                            //           .restaurants![index].resId);
                                            //   if (removeModel!.responseCode == "1") {
                                            //     UtilityHlepar.getToast(
                                            //         "Service Deleted Successfully!");
                                            //     setState(() {
                                            //       CircularProgressIndicator();
                                            //       getVendorAllServices();
                                            //     });
                                            //   }
                                            // },
                                            icon: Icon(Icons.delete_rounded,
                                                size: 18),
                                            label: Text("Delete"),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                    ],
                                  ),
                                );
                              },
                            ),
                  // FutureBuilder(
                  //     future: getVendorAllServices(),
                  //     builder: (BuildContext context, AsyncSnapshot snapshot) {
                  //       VendorServiceModel vendorModel = snapshot.data;
                  //       //print("checking error ${snapshot.hasError} and ${snapshot.error}");
                  //       if (snapshot.hasData) {
                  //         return vendorModel.status == 1
                  //             ? Container(
                  //           child: ListView.builder(
                  //             shrinkWrap: true,
                  //             physics: ClampingScrollPhysics(),
                  //             itemCount: vendorModel.restaurants!.length,
                  //             itemBuilder: (context, index) {
                  //               return Card(
                  //                 shape: RoundedRectangleBorder(
                  //                   borderRadius:
                  //                   BorderRadius.circular(10.0),
                  //                 ),
                  //                 margin: EdgeInsets.all(10.0),
                  //                 child: Column(
                  //                   children: [
                  //                     ListTile(
                  //                       leading: Container(
                  //                         width: 100,
                  //                         // height: 200,
                  //                         child: ClipRRect(
                  //                           borderRadius:
                  //                           BorderRadius.circular(10.0),
                  //                           child: vendorModel.restaurants![index].logo == ""
                  //                               ? Image.asset(
                  //                               "images/Placeholder.png")
                  //                               : Image.network(
                  //                             "${vendorModel.restaurants![index].logo![0].toString()}",
                  //                             fit: BoxFit.cover,
                  //                             width: 100,
                  //                             height: 200,
                  //                           ),
                  //                         ),
                  //                       ),
                  //                       title: Text(
                  //                         "${vendorModel.restaurants![index].resName}",
                  //                         style: TextStyle(
                  //                             fontWeight: FontWeight.bold,
                  //                             fontSize: 16),
                  //                       ),
                  //                       subtitle: Column(
                  //                         crossAxisAlignment:
                  //                         CrossAxisAlignment.start,
                  //                         children: [
                  //                           SizedBox(
                  //                             height: 8.0,
                  //                           ),
                  //                           Text(
                  //                               "${vendorModel.restaurants![index].cName}"),
                  //                           SizedBox(
                  //                             height: 5.0,
                  //                           ),
                  //                           Text(
                  //                               "₹ ${vendorModel.restaurants![index].price}"),
                  //                           SizedBox(
                  //                             height: 5.0,
                  //                           ),
                  //                           Row(
                  //                             mainAxisAlignment:
                  //                             MainAxisAlignment
                  //                                 .spaceBetween,
                  //                             children: [
                  //                               // Text.rich(
                  //                               //     TextSpan(children: [
                  //                               //       WidgetSpan(
                  //                               //           child: Icon(
                  //                               //             Icons
                  //                               //                 .watch_later_outlined,
                  //                               //             size: 15,
                  //                               //           )),
                  //                               //       TextSpan(
                  //                               //           text:
                  //                               //           " ${vendorModel.restaurants![index].hours}"),
                  //                               //     ])),
                  //                               Text.rich(
                  //                                   TextSpan(children: [
                  //                                     WidgetSpan(
                  //                                         child: Icon(
                  //                                           Icons.star,
                  //                                           color: Colors.yellow,
                  //                                           size: 15,
                  //                                         )),
                  //                                     TextSpan(text:
                  //                                     " ${vendorModel.restaurants![index].reviewCount}"),
                  //                                   ])),
                  //                             ],
                  //                           ),
                  //                           SizedBox(
                  //                             height: 5.0,
                  //                           ),
                  //                         ],
                  //                       ),
                  //                     ),
                  //                     Divider(
                  //                       indent: 15.0,
                  //                       endIndent: 15.0,
                  //                       thickness: 1.0,
                  //                     ),
                  //                     Row(
                  //                       mainAxisAlignment:
                  //                       MainAxisAlignment.spaceAround,
                  //                       children: [
                  //                         TextButton.icon(
                  //                           onPressed: () async{
                  //                             bool result = await Navigator.push(
                  //                                 context,
                  //                                 MaterialPageRoute(
                  //                                     builder: (context) => EditServices(
                  //                                       city: vendorModel.restaurants![index].cityId,
                  //                                       country: vendorModel.restaurants![index].countryId,
                  //                                       state: vendorModel.restaurants![index].stateId,
                  //                                       logo: vendorModel.restaurants![index].logo,
                  //                                       serviceName: vendorModel.restaurants![index].resName,
                  //                                       catId: vendorModel.restaurants![index].catId,
                  //                                       serviceCharge: vendorModel.restaurants![index].price,
                  //                                       // serviceTime: vendorModel.restaurants![index].hours,
                  //                                       subCatId: vendorModel.restaurants![index].scatId,
                  //                                       serviceId: vendorModel.restaurants![index].resId,
                  //                                       serviceImage: vendorModel.restaurants![index].logo,
                  //                                       subName: vendorModel.restaurants![index].subCat,
                  //                                       serviceDescription: vendorModel.restaurants![index].resDesc,
                  //                                       childName: vendorModel.restaurants![index].cName,
                  //                                       // experts: vendorModel.restaurants![index].experts,
                  //                                     )));
                  //                             if(result == true){
                  //                               setState(() {
                  //                                 CircularProgressIndicator();
                  //                                 getVendorAllServices();
                  //                               });
                  //                             }
                  //                           },
                  //                           icon: Icon(
                  //                               Icons.edit_note_outlined,
                  //                               size: 18),
                  //                           label: Text("Edit Service"),
                  //                           style: TextButton.styleFrom(
                  //                               primary: AppColor()
                  //                                   .colorPrimaryDark()),
                  //                         ),
                  //                         TextButton.icon(
                  //                           onPressed: () async {
                  //                             RemoveServiceModel?
                  //                             removeModel =
                  //                             await removeServices(
                  //                                 vendorModel
                  //                                     .restaurants![index].resId);
                  //                             if (removeModel!.responseCode == "1") {
                  //                               UtilityHlepar.getToast(
                  //                                   "Service Deleted Successfully!");
                  //                               setState(() {
                  //                                 CircularProgressIndicator();
                  //                                 getVendorAllServices();
                  //                               });
                  //                             }
                  //                           },
                  //                           icon: Icon(Icons.delete_rounded,
                  //                               size: 18),
                  //                           label: Text("Delete"),
                  //                           style: TextButton.styleFrom(
                  //                               primary: Colors.green),
                  //                         ),
                  //                       ],
                  //                     ),
                  //                   ],
                  //                 ),
                  //               );
                  //             },
                  //           ),
                  //         )
                  //             : Container(
                  //           height: MediaQuery.of(context).size.height/1.5,
                  //               child: Center(
                  //           child: Text("No Services Found"),
                  //         ),
                  //             );
                  //       } else if (snapshot.hasError) {
                  //         return Icon(Icons.error_outline);
                  //       } else {
                  //         return Container(
                  //             height: MediaQuery.of(context).size.height/1.5,
                  //             child: Center(child: Image.asset("images/icons/loader.gif")));
                  //       }
                  //     }),
                  SizedBox(
                    height: 4.02.h,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  TimeOfDay? fromTime;
  TimeOfDay? toTime;

  String _formatTimeOfDay(TimeOfDay time) {
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  /// Backend stores 24-hour time (e.g. 16:00:00). AM/PM strings lose PM info.
  String _formatTimeForApi(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00';
  }

  String _formatDisplayTime(String? value) {
    if (value == null || value.trim().isEmpty) return '--:--';
    final parsed = _parseTimeString(value);
    if (parsed != null) return _formatTimeOfDay(parsed);
    return value.trim();
  }

  TimeOfDay? _parseTimeString(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final trimmed = value.trim();

    final match = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?\s*(AM|PM|am|pm)?$')
        .firstMatch(trimmed);
    if (match != null) {
      var hour = int.parse(match.group(1)!);
      final minute = int.parse(match.group(2)!);
      final amPm = match.group(4)?.toUpperCase();
      if (amPm == 'PM' && hour < 12) hour += 12;
      if (amPm == 'AM' && hour == 12) hour = 0;
      if (hour >= 0 && hour <= 23 && minute >= 0 && minute <= 59) {
        return TimeOfDay(hour: hour, minute: minute);
      }
    }

    for (final pattern in [
      'hh:mm a',
      'h:mm a',
      'HH:mm:ss',
      'H:mm:ss',
      'HH:mm',
    ]) {
      try {
        final parsed = DateFormat(pattern).parse(trimmed);
        return TimeOfDay(hour: parsed.hour, minute: parsed.minute);
      } catch (_) {}
    }
    return null;
  }

  Future<TimeOfDay?> _showAmPmTimePicker(
    BuildContext context, {
    required TimeOfDay initialTime,
  }) {
    return showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }

  Future<void> _showTimeSlotPopup(BuildContext context,
      {required ManageServiceModel manageServiceModel,
      required bool isEdit,
      TimeSlot? timeSlot}) async {
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(isEdit ? 'Edit Time Slot' : 'Add Time Slot'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: Text(
                        'From : ${fromTime != null ? _formatTimeOfDay(fromTime!) : '--:--'}'),
                    trailing: Icon(Icons.access_time),
                    onTap: () async {
                      TimeOfDay? pickedTime = await _showAmPmTimePicker(
                        context,
                        initialTime: fromTime ?? TimeOfDay.now(),
                      );
                      if (pickedTime != null) {
                        setState(() => fromTime = pickedTime);
                        if (toTime != null &&
                            !_isValidTimeRange(fromTime!, toTime!)) {
                          setState(() => toTime = null);
                        }
                      }
                    },
                  ),
                  ListTile(
                    title: Text(
                        'To : ${toTime != null ? _formatTimeOfDay(toTime!) : '--:--'}'),
                    trailing: Icon(Icons.access_time),
                    onTap: () async {
                      if (fromTime == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text('Please select From Time first!')),
                        );
                        return;
                      }
                      TimeOfDay? pickedTime = await _showAmPmTimePicker(
                        context,
                        initialTime: toTime ??
                            fromTime!.replacing(minute: fromTime!.minute + 1),
                      );
                      if (pickedTime != null &&
                          _isValidTimeRange(fromTime!, pickedTime)) {
                        setState(() => toTime = pickedTime);
                      } else if (pickedTime != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content:
                                  Text('To Time must be after From Time!')),
                        );
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel'),
                ),
                isTimeLoading == true
                    ? CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: (fromTime != null && toTime != null)
                            ? () async {
                                // Handle the time slot data here

                                // print(
                                //     'Time Slot: ${timeFormat.format(DateTime(0, 0, 0, fromTime!.hour, fromTime!.minute))} - ${timeFormat.format(DateTime(0, 0, 0, toTime!.hour, toTime!.minute))}');
                                setState(() {
                                  isTimeLoading = true;
                                });
                                bool? result = isEdit == true
                                    ? await editTimeSlot(
                                        _formatTimeForApi(fromTime!),
                                        _formatTimeForApi(toTime!),
                                        timeSlot!.id.toString(),
                                        context: context)
                                    : await addTimeSlots(
                                        _formatTimeForApi(fromTime!),
                                        _formatTimeForApi(toTime!),
                                        manageServiceModel.id.toString(),
                                        context: context);

                                setState(() {
                                  isTimeLoading = false;
                                });
                                Navigator.pop(context);
                              }
                            : null,
                        child: Text('Save'),
                      ),
              ],
            );
          },
        );
      },
    );
  }

  bool isTimeLoading = false;

  bool _isValidTimeRange(TimeOfDay from, TimeOfDay to) {
    final fromMinutes = from.hour * 60 + from.minute;
    final toMinutes = to.hour * 60 + to.minute;
    return toMinutes > fromMinutes;
  }

  Future<bool> addTimeSlots(
    String fromTime,
    String toTime,
    String serviceId, {
    required BuildContext context,
  }) async {
    try {
      // Create the request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://eyjtent.com/api/v3/seller/services/add_time_slots'),
      );

      // Add service_id and time slots to the request
      request.fields['service_id'] = serviceId;
      request.fields['from_time[]'] = fromTime;
      request.fields['to_time[]'] = toTime;

      // Retrieve the token
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString(AppConstants.token) ?? "";

      // Add authorization header
      request.headers.addAll({'Authorization': 'Bearer $token'});

      // Send the request
      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        print("Time slots added successfully.");
        final str = await response.stream.bytesToString();
        final jsonResponse = json.decode(str);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Time slots added successfully!')),
        );
        getServiceList();
        return true;
      } else {
        print("Failed to add time slots. Status Code: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      print("Exception occurred: $e");
      return false;
    }
  }

  Future<bool> editTimeSlot(
    String fromTime,
    String toTime,
    String slotId, {
    required BuildContext context,
  }) async {
    try {
      // Retrieve the token
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString(AppConstants.token) ?? "";

      // Create the request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
          'https://eyjtent.com/api/v3/seller/services/upadte_time_slot',
        ),
      );

      // Add service_id and time slots to the request
      request.fields['slot_id'] = slotId;
      request.fields['from_time'] = fromTime;
      request.fields['to_time'] = toTime;
      request.headers['Authorization'] = 'Bearer $token';

      // Log request details

      print("Request Fields: ${request.fields}");

      // Send the request
      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final jsonResponse = json.decode(responseBody);

        print("Service updated successfully: $jsonResponse");
        UtilityHlepar.getToast('Time slot updated successfully');
        getServiceList();
        return true;
      } else {
        print("Failed to edit slot. Status Code: ${response.statusCode}");

        return false;
      }
    } catch (e, stackTrace) {
      print("Exception occurred: $e");
      print("Stack trace: $stackTrace");
      UtilityHlepar.getToast('An error occurred. Please try again.');

      setState(() {
        isLoading = false;
      });
      return false;
    }
  }

  Future<bool>? deleteTimeSlot(String id) async {
    // Define the URL for the API request
    final url =
        'https://eyjtent.com/api/v3/seller/services/delete_time_slot/$id';

    try {
      // Retrieve the token from SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString(AppConstants.token) ?? "";

      // Set the headers with the Authorization token
      final headers = {'Authorization': 'Bearer $token'};

      // Send the DELETE request with headers
      final response = await http.post(Uri.parse(url), headers: headers);

      // Process the response
      if (response.statusCode == 200) {
        final responseBody = response.body;
        var value = json.decode(responseBody);
        UtilityHlepar.getToast(value["message"]);
        getServiceList();
        //Navigator.pop(context);
        return true;
      } else {
        // Handle non-200 responses
        print('Failed to delete service. Status code: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      // Handle exceptions
      print('Error occurred while deleting service: $e');
      return false;
    }
  }

  List<ManageServiceModel> manageServiceList = [];
  List enablelist = [];

  bool isLoading = true;

  Future<void> getServiceList() async {
    try {
      setState(() {
        isLoading = true;
      });
      // Retrieve user ID and token
      var userId = await MyToken.getUserID();
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString(AppConstants.token) ?? "";

      // Define headers
      var headers = {
        'Authorization': 'Bearer $token',
        'Cookie':
            'ci_session=a0fad83c35b72f9b6b96e4fc773d876b8d6ca021', // Include only if required
      };

      // Make GET request
      final response = await http.get(
        Uri.parse("https://eyjtent.com/api/v3/seller/services/list"),
        headers: headers,
      );

      // Check for successful response
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as List; // Parse JSON
        manageServiceList =
            jsonData.map((item) => ManageServiceModel.fromJson(item)).toList();
        setState(() {
          isLoading = false;
        });
        // Update enablelist and vendorServiceModel
      } else {
        setState(() {
          isLoading = false;
        });
        print("Error: ${response.reasonPhrase}");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print("Exception occurred: $e");
    }
  }

  Future<bool>? removeService(String id) async {
    // Define the URL for the API request
    final url = 'https://eyjtent.com/api/v3/seller/services/delete/$id';

    try {
      // Retrieve the token from SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString(AppConstants.token) ?? "";

      // Set the headers with the Authorization token
      final headers = {'Authorization': 'Bearer $token'};

      // Send the DELETE request with headers
      final response = await http.delete(Uri.parse(url), headers: headers);

      // Process the response
      if (response.statusCode == 200) {
        final responseBody = response.body;
        var value = json.decode(responseBody);
        UtilityHlepar.getToast(value["message"]);
        Navigator.pop(context);
        return true;
      } else {
        // Handle non-200 responses
        print('Failed to delete service. Status code: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      // Handle exceptions
      print('Error occurred while deleting service: $e');
      return false;
    }
  }
}

class _ExpandableServiceDescription extends StatefulWidget {
  final String text;
  final int collapsedMaxLines;

  const _ExpandableServiceDescription({
    required this.text,
    this.collapsedMaxLines = 3,
  });

  @override
  State<_ExpandableServiceDescription> createState() =>
      _ExpandableServiceDescriptionState();
}

class _ExpandableServiceDescriptionState
    extends State<_ExpandableServiceDescription> {
  bool _expanded = false;

  bool _exceedsMaxLines(String text, TextStyle style, double maxWidth) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: widget.collapsedMaxLines,
      textDirection: Directionality.of(context),
    )..layout(maxWidth: maxWidth);
    return painter.didExceedMaxLines;
  }

  @override
  Widget build(BuildContext context) {
    final style = robotoRegular.copyWith(
      fontSize: Dimensions.fontSizeSmall,
      color: Theme.of(context).hintColor,
      height: 1.45,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final showToggle = _exceedsMaxLines(
          widget.text,
          style,
          constraints.maxWidth,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              alignment: Alignment.topLeft,
              child: Text(
                widget.text,
                style: style,
                maxLines: _expanded ? null : widget.collapsedMaxLines,
                overflow:
                    _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
              ),
            ),
            if (showToggle)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: InkWell(
                  onTap: () => setState(() => _expanded = !_expanded),
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      _expanded ? 'Read less' : 'Read more',
                      style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class Alert {}
