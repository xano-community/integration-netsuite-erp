function "netsuite_update_record" {
  description = "Update (PATCH) fields on an existing NetSuite record"
  input {
    text record_type { description = "Record type, e.g. customer, invoice, salesOrder, vendor" }
    text record_id { description = "Internal id of the record to update" }
    json record { description = "Partial record body with the fields to change, e.g. { email: \"new@acme.com\" }" }
  }
  stack {
    api.request {
      url = "https://" ~ $env.NETSUITE_ACCOUNT_ID ~ ".suitetalk.api.netsuite.com/services/rest/record/v1/" ~ ($input.record_type|url_encode) ~ "/" ~ ($input.record_id|url_encode)
      method = "PATCH"
      headers = ["Authorization: Bearer " ~ $env.NETSUITE_ACCESS_TOKEN, "Content-Type: application/json"]
      params = $input.record
      mock = {
        "updates record": { response: { status: 204, headers: ["Location: https://acct.suitetalk.api.netsuite.com/services/rest/record/v1/customer/101"], result: null } }
      }
    } as $api_result

    precondition (($api_result.response.status >= 200) && ($api_result.response.status < 300)) {
      error_type = "standard"
      error = "NetSuite API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result {
      value = {
        status: $api_result.response.status,
        headers: $api_result.response.headers,
        body: $api_result.response.result
      }
    }
  }
  response = $result

  test "updates record" {
    input = { record_type: "customer", record_id: "101", record: { email: "new@acme.com" } }
    expect.to_not_be_null ($response.status)
  }
}
