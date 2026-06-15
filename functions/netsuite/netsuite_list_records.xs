function "netsuite_list_records" {
  description = "List NetSuite records of a given type (returns ids and links)"
  input {
    text record_type { description = "Record type, e.g. customer, invoice, salesOrder, vendor" }
    int limit? { description = "Page size (max 1000)" }
    int offset? { description = "Row offset for paging" }
    text q? { description = "Optional record search filter (NetSuite REST query expression)" }
  }
  stack {
    var $url { value = "https://" ~ $env.NETSUITE_ACCOUNT_ID ~ ".suitetalk.api.netsuite.com/services/rest/record/v1/" ~ ($input.record_type|url_encode) }
    var $sep { value = "?" }

    conditional {
      if (($input.q != null) && ($input.q != "")) {
        var.update $url { value = $url ~ $sep ~ "q=" ~ ($input.q|url_encode) }
        var.update $sep { value = "&" }
      }
    }
    conditional {
      if (($input.limit != null) && ($input.limit > 0)) {
        var.update $url { value = $url ~ $sep ~ "limit=" ~ ($input.limit|to_text) }
        var.update $sep { value = "&" }
      }
    }
    conditional {
      if (($input.offset != null) && ($input.offset >= 0)) {
        var.update $url { value = $url ~ $sep ~ "offset=" ~ ($input.offset|to_text) }
        var.update $sep { value = "&" }
      }
    }

    api.request {
      url = $url
      method = "GET"
      headers = ["Authorization: Bearer " ~ $env.NETSUITE_ACCESS_TOKEN, "Accept: application/json"]
      mock = {
        "lists records": { response: { status: 200, result: { links: [], count: 1, hasMore: false, offset: 0, totalResults: 1, items: [ { id: "101", links: [ { rel: "self", href: "https://acct.suitetalk.api.netsuite.com/services/rest/record/v1/customer/101" } ] } ] } } }
      }
    } as $api_result

    precondition (($api_result.response.status >= 200) && ($api_result.response.status < 300)) {
      error_type = "standard"
      error = "NetSuite API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "lists records" {
    input = { record_type: "customer", limit: 100 }
    expect.to_not_be_null ($response.items)
  }
}
