# Oracle NetSuite Integration for Xano

Read and write NetSuite ERP data from your Xano backend using SuiteTalk REST: run SuiteQL queries and get, list, create, and update records of any type (customers, invoices, sales orders, vendors, and more).

## Functions

| Function | Description |
| --- | --- |
| `netsuite_suiteql` | Run a SuiteQL (SQL-like) query. |
| `netsuite_get_record` | Fetch a single record by type and id. |
| `netsuite_list_records` | List records of a given type. |
| `netsuite_create_record` | Create a record of a given type. |
| `netsuite_update_record` | Patch fields on an existing record. |

## Install

### Option A — Ask Claude Code

With the [Xano MCP](https://github.com/xano-labs/mcp-server) enabled in Claude Code, paste this into Claude:

> Install the integration at https://github.com/xano-community/integration-netsuite-erp into my Xano workspace.

Claude will clone the repo and push the functions to your workspace.

### Option B — Use the Xano CLI

1. Install and authenticate the [Xano CLI](https://docs.xano.com/cli):
   ```sh
   npm install -g @xano/cli
   xano auth
   ```

2. Clone and push this integration:
   ```sh
   git clone https://github.com/xano-community/integration-netsuite-erp.git
   cd integration-netsuite-erp
   xano workspace:push . -w <your-workspace-id>
   ```

   Replace `<your-workspace-id>` with the ID from `xano workspace:list`.

## Configure Credentials

1. In NetSuite, enable SuiteTalk REST Web Services and create an integration record for OAuth2. 2. Complete the OAuth2 flow to obtain an access token (refresh it as needed). 3. In your Xano workspace settings, add NETSUITE_ACCOUNT_ID (your account id in host form, e.g. 1234567 or 1234567-sb1) and NETSUITE_ACCESS_TOKEN. Token-Based Authentication (OAuth1.0a) is also supported by NetSuite but is not used by this integration.

Environment variables used by this integration:

- `NETSUITE_ACCESS_TOKEN`
- `NETSUITE_ACCOUNT_ID`

See `.env.example` for a template.

## Usage

Call any function from another function, task, or API endpoint using `function.run`:

```xs
function.run "netsuite_suiteql" {
  input = {
    // See function signature for required parameters
  }
} as $result
```

## Function Reference

### `netsuite_suiteql`

Executes a SuiteQL SELECT statement against NetSuite via REST web services (with the required Prefer: transient header) and returns the matching rows. Supports limit/offset paging — the most flexible way to read NetSuite data.

### `netsuite_get_record`

Retrieves one record of any supported type (customer, invoice, salesOrder, vendor, etc.) by its internal id, returning the full record object.

### `netsuite_list_records`

Returns a collection of record ids and links for a record type, with optional search filter and limit/offset paging. Follow the per-record link or use Get Record to fetch full details.

### `netsuite_create_record`

Creates a record from a body object. NetSuite returns 204 No Content with the new record id in the Location header; this function returns the status, headers, and body so you can read that id.

### `netsuite_update_record`

Updates an existing record by type and id with a partial body of fields to change. NetSuite returns 204 No Content; this function returns the status and headers.

## License

MIT — see [LICENSE](./LICENSE).
