
-- force reloading of the campaign script
package.loaded["P1_start"] = nil;

collectgarbage();

require "P1_start";
