Go to Claws-Mail, Configuration Menu Item, Preferences for Current
Account Option.

Go to left side bar, page index, OAuth2, select Google as OAuth2
service provider,

Use the following client_id and _secret, taken from Thunderbird source code

see here
https://piware.de/post/2026-08-16-mbsync-gmail-xoauth2/


{
  "client_id": "406964657835-aq8lmia8j95dhl1a2bvharmfk3t1hgqj.apps.googleusercontent.com",
  "client_secret": "kSmqreRr0qwBWJgbf5Y-PjSU"
}

Click Copy Link, open the copied link in a browser,
Log in google account, Click Authorize button,
You will be redirected to a non-existent web page, copy the page
address, it looks like the following

http://127.0.0.1:8888/?iss=https://accounts.google.com&code=4/0AUn6Hd9l2Hd&scope=https://mail.google.com/

paste it back into claws-mail dialog, then click the last Authorize button
