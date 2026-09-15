+++
date = '2026-09-15T23:44:34+08:00'
lastmod = '2026-09-15T23:44:34+08:00'
draft = false
isCJKLanguage = false
title = 'FastAPI - Session-Based Authentication'
description = 'Implement user authentication in FastAPI with the built-in SessionMiddleware'
summary = 'Session-based user authentication with the built-in SessionMiddleware'
categories = ["program"]
tags = ["python", "fastapi", "AI-Translated"]
keywords = ["fastapi", "session", "auth"]
slug = 'session-auth-in-fastapi'
+++

## Introduction

FastAPI can implement signed-cookie session authentication quite easily via the SessionMiddleware underneath Starlette. The idea is to serialize and sign the session data, store it in a client cookie, and then on later requests the server verifies the signature and restores the data — thereby "remembering" the user's state.

## Signed Cookies

Before using SessionMiddleware, you also need to install `itsdangerous`. This library securely signs and serializes data so it can't be tampered with in transit.

> NOTE: A signature only prevents tampering, not reading. The cookie payload is just base64-encoded, so anyone can decode it and read the contents — never put sensitive information in there.
> Cookies are capped at 4KB, so keep the data small.
> The server cannot unilaterally revoke a session.

```shell
python -m pip install itsdangerous
```

`main.py`

```python
from http import HTTPStatus
from fastapi import FastAPI, Request, Depends, HTTPException
from fastapi.responses import JSONResponse
from starlette.middleware.sessions import SessionMiddleware
from pydantic import BaseModel, Field
import uvicorn

app = FastAPI()

app.add_middleware(
    SessionMiddleware,
    secret_key="your-secret-key-here",  # Replace this!
    max_age=300,                        # Session lifetime in seconds
    same_site="lax",                    # CSRF protection
    https_only=False,                   # Set to True in production over HTTPS; maps to the cookie's Secure flag, meaning send only over HTTPS
)

mock_db = {
    "users": [
        {
            "username": "zhangsan",
            "password": "123456",
        },
        {
            "username": "lisi",
            "password": "lisi_pass",
        },
    ],
}

class LoginRequest(BaseModel):
    username: str = Field(..., description="Username")
    password: str = Field(..., description="Password")

@app.post("/login")
async def login(request: Request, payload: LoginRequest):
    # Simulated login check
    flag = False
    for user in mock_db["users"]:
        if user["username"] == payload.username and user["password"] == payload.password:
            flag = True
            break
    if not flag:
        return JSONResponse(content={"error": {"code": HTTPStatus.UNAUTHORIZED, "description": "Login failed"}}, status_code=HTTPStatus.UNAUTHORIZED)

    # On successful login, store the username in the session
    request.session["user"] = payload.username

    return JSONResponse(content={"message": "Logged in"}, status_code=HTTPStatus.OK)

async def get_current_user(request: Request):
    user_id = request.session.get("user")
    if not user_id:
        raise HTTPException(status_code=HTTPStatus.UNAUTHORIZED, detail="Not logged in")

    return {"user_id": user_id}

@app.get("/profile")
async def get_profile(current_user: dict = Depends(get_current_user)):
    return JSONResponse(content={"user_id": current_user["user_id"]}, status_code=HTTPStatus.OK)

@app.post("/logout")
async def logout(request: Request, current_user: dict = Depends(get_current_user)):
    # After logout, clear the user info from the session
    # With signed cookies the cookie still exists — a client can keep using an unexpired cookie to access resources
    request.session.clear()
    return JSONResponse(content={"message": "Logged out"}, status_code=HTTPStatus.OK)

if __name__ == "__main__":
    uvicorn.run(app, host="127.0.0.1", port=8000)
```

Testing it with curl:

```shell
# Log in
$ curl -v -X POST http://127.0.0.1:8000/login -H 'Content-Type:application/json' -d '{"username": "zhangsan", "password": "123456"}'                             
Note: Unnecessary use of -X or --request, POST is already inferred.
*   Trying 127.0.0.1:8000...
* Connected to 127.0.0.1 (127.0.0.1) port 8000
* using HTTP/1.x
> POST /login HTTP/1.1
> Host: 127.0.0.1:8000
> User-Agent: curl/8.14.1
> Accept: */*
> Content-Type:application/json
> Content-Length: 46
> 
* upload completely sent off: 46 bytes
< HTTP/1.1 200 OK
< date: Tue, 15 Sep 2026 13:01:34 GMT
< server: uvicorn
< content-length: 23
< content-type: application/json
< vary: Cookie
< set-cookie: session=eyJ1c2VyIjogInpoYW5nc2FuIn0=.aqlBrg.dCAxuZomyvLQiaL-dZP9zYL1dVg; path=/; Max-Age=300; httponly; samesite=lax
< 
* Connection #0 to host 127.0.0.1 left intact
{"message":"Logged in"}
```

Accessing a protected endpoint without the cookie fails authentication:

```shell
$ curl -v http://127.0.0.1:8000/profile 
*   Trying 127.0.0.1:8000...
* Connected to 127.0.0.1 (127.0.0.1) port 8000
* using HTTP/1.x
> GET /profile HTTP/1.1
> Host: 127.0.0.1:8000
> User-Agent: curl/8.14.1
> Accept: */*
> 
* Request completely sent off
< HTTP/1.1 401 Unauthorized
< date: Tue, 15 Sep 2026 13:01:40 GMT
< server: uvicorn
< content-length: 26
< content-type: application/json
< vary: Cookie
< 
* Connection #0 to host 127.0.0.1 left intact
{"detail":"Not logged in"}

# Access the protected endpoint with the cookie
$ curl -v http://127.0.0.1:8000/profile -b 'session=eyJ1c2VyIjogInpoYW5nc2FuIn0=.aqlBrg.dCAxuZomyvLQiaL-dZP9zYL1dVg; path=/; Max-Age=300; httponly; samesite=lax'
*   Trying 127.0.0.1:8000...
* Connected to 127.0.0.1 (127.0.0.1) port 8000
* using HTTP/1.x
> GET /profile HTTP/1.1
> Host: 127.0.0.1:8000
> User-Agent: curl/8.14.1
> Accept: */*
> Cookie: session=eyJ1c2VyIjogInpoYW5nc2FuIn0=.aqlBrg.dCAxuZomyvLQiaL-dZP9zYL1dVg; path=/; Max-Age=300; httponly; samesite=lax
> 
* Request completely sent off
< HTTP/1.1 200 OK
< date: Tue, 15 Sep 2026 13:01:45 GMT
< server: uvicorn
< content-length: 22
< content-type: application/json
< vary: Cookie
< 
* Connection #0 to host 127.0.0.1 left intact
{"user_id":"zhangsan"}
```

Logging out. Because we're using signed cookies, the server can't revoke them unilaterally — in practice a client can still access resources with an unexpired cookie and must delete it itself. A compliant browser will delete the cookie, but a non-compliant client... well.

```shell
$ curl -v -X POST http://127.0.0.1:8000/logout -b 'session=eyJ1c2VyIjogInpoYW5nc2FuIn0=.aqlBrg.dCAxuZomyvLQiaL-dZP9zYL1dVg; path=/; Max-Age=300; httponly; samesite=lax'
*   Trying 127.0.0.1:8000...
* Connected to 127.0.0.1 (127.0.0.1) port 8000
* using HTTP/1.x
> POST /logout HTTP/1.1
> Host: 127.0.0.1:8000
> User-Agent: curl/8.14.1
> Accept: */*
> Cookie: session=eyJ1c2VyIjogInpoYW5nc2FuIn0=.aqlBrg.dCAxuZomyvLQiaL-dZP9zYL1dVg; path=/; Max-Age=300; httponly; samesite=lax
> 
* Request completely sent off
< HTTP/1.1 200 OK
< date: Tue, 15 Sep 2026 13:01:57 GMT
< server: uvicorn
< content-length: 24
< content-type: application/json
< vary: Cookie
< set-cookie: session=null; path=/; expires=Thu, 01 Jan 1970 00:00:00 GMT; httponly; samesite=lax
< 
* Connection #0 to host 127.0.0.1 left intact
{"message":"Logged out"}
```

## Server-Side In-Memory Sessions

The signed cookie above can only authenticate — it cannot proactively revoke a session. That takes a server-side session.

Keeping session data in server memory is generally suitable only for single-process deployments or local development and testing. To keep the demo simple, the code below is deliberately plain; `MemorySessions`' session lifecycle management should be more rigorous in real use.

In production, sessions are usually stored in a database so the data can be shared across multiple instances.

If you need to kick a user out of all logged-in devices at once, use the username or user ID as the key and put the session IDs in a set. To force logout everywhere, look up that set by the user ID key and clear it.

```python
import time
from http import HTTPStatus
from typing import Dict
from uuid import uuid4

import uvicorn
from fastapi import Depends, FastAPI, HTTPException, Request
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field
from starlette.middleware.sessions import SessionMiddleware

app = FastAPI()

SESSION_TTL = 300
SESSION_SECRET_KEY = "your-secret-key-here"  # Replace this!

app.add_middleware(
    SessionMiddleware,
    secret_key=SESSION_SECRET_KEY,  # Replace this!
    max_age=SESSION_TTL,  # Session lifetime in seconds
    same_site="lax",  # CSRF protection
    https_only=False,  # Set to True in production over HTTPS; maps to the cookie's Secure flag, meaning send only over HTTPS
)

mock_db = {
    "users": [
        {
            "username": "zhangsan",
            "password": "123456",  # In production, passwords should never be transmitted or stored in plaintext
        },
        {
            "username": "lisi",
            "password": "lisi_pass",
        },
    ],
}


class MemorySessions:
    session_cache: Dict[
        str, tuple[str, int]
    ] = {}  # Using a class attribute as a singleton here — avoid this pattern in production

    def set(self, username: str) -> str:
        """Set a session

        Returns:
            str: session_id
        """
        session_id = str(uuid4())
        expire_at = int(time.time()) + SESSION_TTL

        self.session_cache[session_id] = (username, expire_at)
        return session_id

    def get(self, sess_id: str) -> str:
        """Get a session

        Returns:
            str: username
        """
        item = self.session_cache.get(sess_id)
        if not item:
            return ""

        username, expire_at = item
        if expire_at < int(time.time()):
            del self.session_cache[sess_id]
            return ""
        # SessionMiddleware only sets a relative expiry that slides; if you want to refresh the expiry, implement it yourself
        # self.session_cache[sess_id] = (username, int(time.time()) + SESSION_TTL)
        return username

    def delete(self, sess_id: str = ""):
        """Delete a session"""
        self.session_cache.pop(sess_id, None)

    def clean(self):
        """Clear all sessions, logging out every user"""
        self.session_cache.clear()


class LoginRequest(BaseModel):
    username: str = Field(..., description="Username")
    password: str = Field(..., description="Password")


@app.post("/login")
async def login(request: Request, payload: LoginRequest):
    # Simulated login check
    flag = False
    for user in mock_db["users"]:
        if (
            user["username"] == payload.username
            and user["password"] == payload.password
        ):
            flag = True
            break
    if not flag:
        return JSONResponse(
            content={
                "error": {"code": HTTPStatus.UNAUTHORIZED, "description": "Login failed"}
            },
            status_code=HTTPStatus.UNAUTHORIZED,
        )

    # On successful login, store the username in the session
    sess = MemorySessions()
    session_id = sess.set(payload.username)
    request.session["session_id"] = session_id

    return JSONResponse(content={"message": "Logged in"}, status_code=HTTPStatus.OK)


async def get_current_user(request: Request) -> dict:
    """Get the current logged-in user, for dependency injection"""
    session_id = request.session.get("session_id")
    if not session_id:
        raise HTTPException(status_code=HTTPStatus.UNAUTHORIZED, detail="Not logged in")

    sess = MemorySessions()
    user = sess.get(session_id)
    if not user:
        request.session.clear()  # Clear the user info from the session
        raise HTTPException(status_code=HTTPStatus.UNAUTHORIZED, detail="Not logged in")

    return {"user": user, "session_id": session_id}


@app.get("/profile")
async def get_profile(current_user: dict = Depends(get_current_user)):
    return JSONResponse(
        content={"user": current_user["user"]}, status_code=HTTPStatus.OK
    )


@app.post("/logout")
async def logout(request: Request, current_user: dict = Depends(get_current_user)):
    """Log out"""
    # NOTE: If the user's cookie has already expired, get_current_user raises an exception.
    # Here we assume the user logs out proactively before the cookie expires.

    request.session.clear()

    sess = MemorySessions()
    sess.delete(current_user["session_id"])
    return JSONResponse(content={"message": "Logged out"}, status_code=HTTPStatus.OK)


# @app.get("/sessions")
# async def get_cached():
#     """Get all sessions; for debugging only"""
#     sess = MemorySessions()
#     return JSONResponse(
#         content={"sessions": sess.session_cache}, status_code=HTTPStatus.OK
#     )


if __name__ == "__main__":
    uvicorn.run(app, host="127.0.0.1", port=8000)
```
