const blocked = require("../App/Filter.js");
const assert = require("node:assert/strict");
for (const path of ["/reel/x/","/reels","/EXPLORE/","/explore/tags/x","/user/reels/","/share/reel/x"])
  assert.equal(blocked(path),true,path);
for (const path of ["/","/stories/reels/","/stories/alex/42","/direct/inbox/","/p/12/","/accounts/login/","/reelclub/"])
  assert.equal(blocked(path),false,path);
console.log("13 route checks passed");
