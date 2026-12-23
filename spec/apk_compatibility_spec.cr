require "spec"
require "../src/alpine_iso"

describe AlpineISO::APKCompatibility do
  it "removes the obsolete apk-tools v2 no-chown option" do
    script = "apk --root \"$APKROOT\" add --initdb --no-chown\n"
    expected = "apk --root \"$APKROOT\" add --initdb\n"

    AlpineISO::APKCompatibility.patch_mkimage(script).should eq(expected)
  end

  it "leaves scripts that do not use the obsolete option unchanged" do
    script = "apk --root \"$APKROOT\" add --initdb\n"

    AlpineISO::APKCompatibility.patch_mkimage(script).should eq(script)
  end
end
