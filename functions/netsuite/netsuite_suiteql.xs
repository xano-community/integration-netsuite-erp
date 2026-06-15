function "netsuite_suiteql" {
  description = "Run a SuiteQL query against NetSuite via REST web services"
  input {
    text query { description = "A SuiteQL SELECT statement, e.g. \"SELECT id, companyName FROM customer WHERE isInactive = 'F'\"" }
    int limit? { description = "Page size (max 1000)" }
    int offset? { description = "Row offset for paging" }
  }
  stack {
    var $url { value = "https://" ~ $env.NETSUITE_ACCOUNT_ID ~ ".suitetalk.api.netsuite.com/services/rest/query/v1/suiteql" }
    var $sep { value = "?" }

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
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.NETSUITE_ACCESS_TOKEN, "Content-Type: application/json", "Prefer: transient"]
      params = { q: $input.query }
      mock = {
        "runs suiteql": { response: { status: 200, result: { links: [], count: 1, hasMore: false, offset: 0, totalResults: 1, items: [ { id: "101", companyname: "Trey Research" } ] } } }
      }
    } as $api_result

    precondition (($api_result.response.status >= 200) && ($api_result.response.status < 300)) {
      error_type = "standard"
      error = "NetSuite API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "runs suiteql" {
    input = { query: "SELECT id, companyName FROM customer", limit: 100 }
    expect.to_not_be_null ($response.items)
  }
}
