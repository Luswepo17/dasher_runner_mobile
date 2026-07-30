class APIConstants {
  ///Local
  // static const String baseUrl = 'http://[IP_ADDRESS]/v1';
  // static const String wsUrl = 'ws://[IP_ADDRESS]/v1/ws';
  // static const String trackUrl = 'http://192.168.0.136:8050/v1';

  ///Online
  static const String baseUrl = 'https://dashr.macrofox.org/v1';
  static const String wsUrl = 'ws://dashr.macrofox.org/v1/ws';

  static const String mechanicTrackLocation = "user/mechanic/track/location";
  static const String mechanicHistoryEndpoint = "user/mechanic/history";
  static const String completeJobEndpoint = "user/mechanic/requests/complete";

  static const String loginendpoint = "auth/login";
  static const String registrationendpoint = "auth/register";
  static const String transactionhistoryendpoint = "api/my-transactions";
  static const String transactionStatusendpoint = "api/get-transaction-status";
  static const String modesendpoint = "/api/payment-modes";
  static const String userdetailsendpoint = "api/user-details";
  static const String channelsendpoint = "/api/payment/modes/";
  static const String requesttopay = "api/payment/process";
  static const String payBill = "api/bill-payments/purchase";
  static const String transactiondetails = "api/transactions";
  static const String getBillCustomerName =
      "api/bill-payments/get-bill-customer";
  static const String purchasePackage = "api/bill-payments/purchase-voucher";
  static const String requestToPayPackages = "api/request-to-pay/";

  static const String deviceregistrationendpoint = "pos/register";

  static const String pinglocationendpoint = "location/register";
  static const String checkupdateendpoint = "app/update";
  //static const String mnostatusendpoint = "mno/status";
  static const String transactiontimeoutendpoint = "portal/mmp/settimeout";
  static const String transactionstatusendpoint = "portal/mmp/txn/status";
  static const String narrationendpoint = "portal/mmp/narration";
  static const String transactiondetailsendpoint = "portal/mmp/txn/details/";

  static const String terminaltypesendpoint = "terminal-types/get";

  // Service Request Endpoints
  static const String createRequestEndpoint = "user/requests";
  static const String getOffersEndpoint = "user/requests/%s/offers";
  static const String acceptOfferEndpoint = "user/requests/offers/accept";
  static const String makeOfferEndpoint = "user/requests/offers";
  static const String kycEndpoint = "auth/kyc";
}
