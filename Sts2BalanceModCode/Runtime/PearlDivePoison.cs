using HarmonyLib;
using MegaCrit.Sts2.Core.Combat;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Hooks;
using MegaCrit.Sts2.Core.Models.Powers;
using MegaCrit.Sts2.Core.Runs;
using STS2RitsuLib;
using STS2RitsuLib.RunData;

namespace Sts2BalanceMod.Sts2BalanceModCode.Runtime;

/// <summary>
/// Target: Hook.BeforeCombatStart. Keep each diver's bites across rooms and saves.
/// WARNING: CombatManager awaits this hook after combat setup and before the first turn.
/// Keep the consumer active for existing saves even when new dives are disabled.
/// </summary>
[HarmonyPatch(typeof(Hook), nameof(Hook.BeforeCombatStart))]
internal static class PearlDivePoison
{
  private sealed class Pending
  {
    public int Dose { get; set; }
  }

  private static PlayerRunSavedData<Pending> _pending = null!;

  internal static void Register() =>
    _pending = RitsuLibFramework.GetRunSavedDataStore(BalanceModEntry.ModId)
      .RegisterPerPlayer("pearl_dive_poison", () => new Pending(), new RunSavedDataOptions
      {
        WritePolicy = RunSavedDataWritePolicy.WhenSet
      });

  internal static void Add(Player player, int amount)
  {
    _pending.Modify(player, value => value.Dose += amount);
  }

  private static void Postfix(IRunState runState, ICombatState? combatState, ref Task __result)
  {
    if (runState is RunState run && combatState != null)
      __result = ApplyAfterSetup(__result, run, combatState);
  }

  private static async Task ApplyAfterSetup(Task setup, RunState run, ICombatState combat)
  {
    await setup;
    foreach (Player player in combat.Players)
    {
      if (!player.Creature.IsAlive || !_pending.TryGet(run, player.NetId, out var pending) || pending.Dose <= 0)
        continue;
      await PowerCmd.Apply<PoisonPower>(new ThrowingPlayerChoiceContext(), player.Creature, pending.Dose, null, null);
      _pending.Remove(run, player.NetId);
    }
  }
}
