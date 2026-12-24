# Docker Hub Repository Deleter

A Bash script that authenticates to Docker Hub via the v2 API, lists the authenticated user's repositories, and deletes them, leaving the account otherwise intact.

> **Note:** This script was generated with the assistance of an AI assistant.

## Prerequisites

- `bash`
- `curl`
- `jq`

## Installation

1. Clone or copy the script into a directory.
2. Create a **`secrets`** file next to `delete.sh` (do **not** commit this file to VCS).

```text
# secrets (gitignored)
export USER="your_dockerhub_username"
export PAT="your_dockerhub_personal_access_token_or_password"
```

 (Make sure never to check in the `secrets` file.)

## Usage

Run the script from the same directory where `delete.sh` and `secrets` reside:

```bash
./delete.sh
```

The script will:

1. Source credentials from `secrets`.
2. Obtain a JWT token from the Docker Hub API (`/v2/users/login/`).
3. List all repositories owned by the specified user.
4. Issue a `DELETE` request for each repository.

**Caution:** Deleting repositories is irreversible. Review the list output before confirming.

## Script Overview

| Step | Description |
|------|-------------|
| **Load secrets** | Reads `USER` and `PAT` from `$(dirname "$0")/secrets`. |
| **Authenticate** | `POST https://hub.docker.com/v2/users/login/` with JSON body `{"username":"...","password":"..."}`. |
| **List repos** | `GET https://hub.docker.com/v2/repositories/<USER>/?page_size=100`. |
| **Delete each repo** | `DELETE https://hub.docker.com/v2/repositories/<USER>/<REPO>/`. |

## License

This project is licensed under the MIT License. See the LICENSE file for details.
