out.ting("scripting.lua loaded");

package.loaded["P2_start"] = nil;

collectgarbage();

require "P2_start";
