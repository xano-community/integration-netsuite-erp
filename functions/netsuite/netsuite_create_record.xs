function "netsuite_create_record" {
  description = "Create a NetSuite record of a given type (NetSuite returns 204 with the new id in the Location header)"
  input {
    text record_type { description = "Record type, e.g. customer, invoice, salesOrder, vendor" }
    json record { description = "The record body, e.g. { companyName: \"Acme\", subsidiary: { id: \"1\" } }" }
  }
  stack {
    api.request {
      url = "https://" ~ $env.NETSUITE_ACCOUNT_ID ~ ".suitetalk.api.netsuite.com/services/rest/record/v1/" ~ ($input.record_type|url_encode)
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.NETSUITE_ACCESS_TOKEN, "Content-Type: application/json"]
      params = $input.record
      mock = {
        "creates record": { response: { status: 204, headers: ["Location: https://acct.suitetalk.api.netsuite.com/services/rest/record/v1/customer/205"], result: null } }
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

  test "creates record" {
    input = { record_type: "customer", record: { companyName: "Acme Corporation", subsidiary: { id: "1" } } }
    expect.to_not_be_null ($response.status)
  }
}
