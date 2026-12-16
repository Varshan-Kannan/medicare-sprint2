const fs = require("fs");
const secret = fs.readFileSync(
  "/run/secrets/jwt_secret", "utf8"
).trim();
console.log(secret ? "JWT secret is available" : "JWT secret is missing");
