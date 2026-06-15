function "netsuite_get_record" {
  description = "Retrieve a single NetSuite record by type and id"
  input {
    text record_type { description = "Record type, e.g. customer, invoice, salesOrder, vendor, vendorBill" }
    text record_id { description = "Internal id of the record" }
  }
  stack {
    api.request {
      url = "https://" ~ $env.NETSUITE_ACCOUNT_ID ~ ".suitetalk.api.netsuite.com/services/rest/record/v1/" ~ ($input.record_type|url_encode) ~ "/" ~ ($input.record_id|url_encode)
      method = "GET"
      headers = ["Authorization: Bearer " ~ $env.NETSUITE_ACCESS_TOKEN, "Accept: application/json"]
      mock = {
        "gets record": { response: { status: 200, result: { id: "101", entityId: "Trey Research", companyName: "Trey Research", email: "ap@treyresearch.com", isInactive: false } } }
      }
    } as $api_result

    precondition (($api_result.response.status >= 200) && ($api_result.response.status < 300)) {
      error_type = "standard"
      error = "NetSuite API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "gets record" {
    input = { record_type: "customer", record_id: "101" }
    expect.to_not_be_null ($response.id)
  }
}
