const String sendEnquiryQuery =
    r'''mutation insert_supply_enquiries_one($supply_enquiries: supply_enquiries_insert_input!) {
  insert_supply_enquiries_one(object: $supply_enquiries) {
    id
    __typename
  }
}''';
