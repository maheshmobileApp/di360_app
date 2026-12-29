const String sendReplyQuery =
    r'''mutation update_supply_enquiries_by_pk($id: uuid!, $supply_enquiries: supply_enquiries_set_input!) {
  update_supply_enquiries_by_pk(pk_columns: {id: $id}, _set: $supply_enquiries) {
    id
    __typename
  }
}''';
