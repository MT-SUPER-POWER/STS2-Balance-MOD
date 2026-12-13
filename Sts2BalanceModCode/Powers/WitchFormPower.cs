using System.Threading.Tasks;
using MegaCrit.Sts2.Core.Commands.Builders;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Entities.Powers;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Rooms;
using MegaCrit.Sts2.Core.ValueProps;
using Sts2BalanceMod.Sts2BalanceModCode.Abstract;
using Sts2BalanceMod.Sts2BalanceModCode.Runtime.Effects;
using STS2RitsuLib.Interop.AutoRegistration;

namespace Sts2BalanceMod.Sts2BalanceModCode.Powers;

/// <summary>
/// 女巫形态能力：在你的回合开始时额外抽牌，并挂载 3D 幽灵战斗特效。
/// </summary>
[RegisterPower]
public sealed class WitchFormPower() : BalancePowerTemplate(PowerType.Buff, PowerStackType.Counter)
{
  private WitchFormVfxController? _vfx;

  public override Task AfterApplied(Creature? applier, CardModel? cardSource)
  {
    EnsureVfxAttached();
    return Task.CompletedTask;
  }

  public override Task AfterPowerAmountChanged(
      PlayerChoiceContext choiceContext,
      PowerModel power,
      decimal amount,
      Creature? applier,
      CardModel? cardSource)
  {
    if (power == this && amount > 0m)
    {
      if (_vfx is not null && _vfx.IsValid)
      {
        _vfx.PulseStack();
      }
      else
      {
        EnsureVfxAttached();
      }
    }

    return Task.CompletedTask;
  }

  public override Task AfterRemoved(Creature oldOwner)
  {
    _vfx?.Dismiss();
    _vfx = null;
    return Task.CompletedTask;
  }

  public override Task AfterDeath(
      PlayerChoiceContext choiceContext,
      Creature creature,
      CardModel? source,
      bool wasRemovalPrevented,
      float deathAnimLength)
  {
    if (creature == Owner && !wasRemovalPrevented)
    {
      _vfx?.Dismiss();
      _vfx = null;
    }

    return Task.CompletedTask;
  }

  public override Task AfterCombatEnd(CombatRoom room)
  {
    _vfx?.Dismiss();
    _vfx = null;
    return Task.CompletedTask;
  }

  public override Task BeforeAttack(AttackCommand command)
  {
    if (command.Attacker == Owner)
    {
      _vfx?.NotifyPreAttack(command);
    }

    return Task.CompletedTask;
  }

  public override Task AfterDamageGiven(
      PlayerChoiceContext choiceContext,
      Creature? dealer,
      DamageResult result,
      ValueProp props,
      Creature target,
      CardModel? cardSource)
  {
    if (dealer == Owner && target != Owner && target.Side != Owner.Side && props.IsPoweredAttack())
    {
      _vfx?.NotifyAttackHit(target);
    }

    return Task.CompletedTask;
  }

  public override Task AfterDamageReceived(
      PlayerChoiceContext choiceContext,
      Creature target,
      DamageResult result,
      ValueProp props,
      Creature? dealer,
      CardModel? cardSource)
  {
    if (target == Owner && (result.TotalDamage > 0 || result.BlockedDamage > 0))
    {
      _vfx?.NotifyHurt();
    }

    return Task.CompletedTask;
  }

  public override decimal ModifyHandDraw(Player player, decimal count)
  {
    if (player != Owner.Player)
    {
      return count;
    }

    return count + (decimal)Amount;
  }

  public override Task AfterModifyingHandDraw()
  {
    Flash();
    if (Owner.Player is not null)
    {
      _vfx?.NotifyBonusDraw(Owner.Player);
    }

    return Task.CompletedTask;
  }

  private void EnsureVfxAttached()
  {
    if (_vfx is not null && _vfx.IsValid)
    {
      return;
    }

    _vfx = WitchFormVfxController.Attach(Owner);
  }
}
