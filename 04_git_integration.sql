/*=============================================================================
  Snowflake demo for Apache Ossie (incubating) — Git integration

  Default: fetch and browse the public demo without credentials.
  GitHub repository: https://github.com/daanalytics/ossie-snowflake-demo.git

  Run as ACCOUNTADMIN or a role with the privileges to create the integration,
  Git repository clone and grants. Run 01_setup.sql first.
=============================================================================*/

USE ROLE ACCOUNTADMIN;
USE DATABASE OSSIE_DEMO;
USE SCHEMA ECOMMERCE;

CREATE OR REPLACE API INTEGRATION ossie_demo_public_git_integration
  API_PROVIDER = GIT_HTTPS_API
  API_ALLOWED_PREFIXES = ('https://github.com/daanalytics/ossie-snowflake-demo.git')
  ENABLED = TRUE
  COMMENT = 'Read-only public access to the Ossie Snowflake demo';

CREATE OR REPLACE GIT REPOSITORY apache_ossie_demo_repo
  API_INTEGRATION = ossie_demo_public_git_integration
  ORIGIN = 'https://github.com/daanalytics/ossie-snowflake-demo.git'
  COMMENT = 'Public Ossie Snowflake demo repository';

ALTER GIT REPOSITORY apache_ossie_demo_repo FETCH;
SHOW GIT BRANCHES IN apache_ossie_demo_repo;
LS @apache_ossie_demo_repo/branches/main/;

GRANT USAGE ON INTEGRATION ossie_demo_public_git_integration TO ROLE OSSIE_DEMO_ROLE;
GRANT READ ON GIT REPOSITORY OSSIE_DEMO.ECOMMERCE.apache_ossie_demo_repo TO ROLE OSSIE_DEMO_ROLE;

-- Snowsight workspace for public, read-only access:
--   1. Go to Projects » Workspaces.
--   2. Choose From Git repository.
--   3. Repository URL: https://github.com/daanalytics/ossie-snowflake-demo.git
--   4. Workspace name: ossie-snowflake-demo
--   5. API integration: OSSIE_DEMO_PUBLIC_GIT_INTEGRATION
--   6. Authentication: Public repository

/* Optional: configure a separate PAT-authenticated workspace only when you
   need to push from Snowsight. Run this block separately with an account that
   has write access and a repository-scoped token with Contents: Read and write.
   Replace the placeholder in a private session. Keep real credentials out of Git.

CREATE OR REPLACE SECRET ossie_demo_push_git_secret
  TYPE = PASSWORD
  USERNAME = 'daanalytics'
  PASSWORD = '<YOUR_GITHUB_PAT>';

CREATE OR REPLACE API INTEGRATION ossie_demo_push_git_integration
  API_PROVIDER = GIT_HTTPS_API
  API_ALLOWED_PREFIXES = ('https://github.com/daanalytics/ossie-snowflake-demo.git')
  ALLOWED_AUTHENTICATION_SECRETS = (OSSIE_DEMO.ECOMMERCE.ossie_demo_push_git_secret)
  ENABLED = TRUE;

GRANT USAGE ON INTEGRATION ossie_demo_push_git_integration TO ROLE OSSIE_DEMO_ROLE;
GRANT USAGE ON SECRET OSSIE_DEMO.ECOMMERCE.ossie_demo_push_git_secret TO ROLE OSSIE_DEMO_ROLE;

   Create a workspace using the same URL, select OSSIE_DEMO_PUSH_GIT_INTEGRATION,
   choose Personal access token, and select OSSIE_DEMO_PUSH_GIT_SECRET.
*/
