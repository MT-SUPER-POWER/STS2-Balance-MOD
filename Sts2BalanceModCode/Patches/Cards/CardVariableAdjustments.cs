using MegaCrit.Sts2.Core.Localization.DynamicVars;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

internal static class CardVariableAdjustments
{
  // Preserve the concrete variable type and other mods' entries. Never mutate a shared template.
  internal static IEnumerable<DynamicVar> AdjustBase(this IEnumerable<DynamicVar> variables, string name, decimal delta)
  {
    foreach (var variable in variables)
    {
      if (variable.Name != name)
      {
        yield return variable;
        continue;
      }

      var adjusted = variable.Clone();
      adjusted.BaseValue += delta;
      yield return adjusted;
    }
  }
}
