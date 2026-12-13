const isReferenceFile = (file) =>
  /(^|\/)docs\/references\//.test(file.replaceAll("\\", "/"));

export default {
  "Sts2BalanceModCode/**/*.cs": [
    "dotnet format Sts2BalanceMod.sln --no-restore --include",
  ],
  "*.md": (files) => {
    const targets = files.filter((file) => !isReferenceFile(file));
    if (targets.length === 0) return [];
    const quoted = targets.map((file) => JSON.stringify(file)).join(" ");
    return [
      `prettier --write --ignore-unknown ${quoted}`,
      `markdownlint-cli2 --fix ${quoted}`,
    ];
  },
};
