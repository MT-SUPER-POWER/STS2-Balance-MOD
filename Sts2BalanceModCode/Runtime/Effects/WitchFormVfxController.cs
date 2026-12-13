using System.Linq;
using Godot;
using MegaCrit.Sts2.Core.Commands.Builders;
using MegaCrit.Sts2.Core.Context;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Nodes.Combat;
using MegaCrit.Sts2.Core.Nodes.Rooms;
using MegaCrit.Sts2.Core.TestSupport;

namespace Sts2BalanceMod.Sts2BalanceModCode.Runtime.Effects;

/// <summary>
/// 运行时控制「女巫形态」3D 幽灵环绕、攻击、受击、额外抽牌伴飞与消散特效。
/// </summary>
public sealed class WitchFormVfxController
{
  private const string ScenePath = "res://Sts2BalanceMod/scenes/cards/witch_form/vfx.tscn";

  private Node2D? _node;

  private WitchFormVfxController(Node2D node)
  {
    _node = node;
  }

  public bool IsValid => _node is not null && GodotObject.IsInstanceValid(_node);

  /// <summary>
  /// 将女巫形态特效挂载到角色视觉根节点最底层，并将前景视口与光照挂载到战斗特效层，
  /// 避免使用会清空其他形态特效的 FormVfxHolder。
  /// </summary>
  public static WitchFormVfxController? Attach(Creature owner)
  {
    if (TestMode.IsOn)
    {
      return null;
    }

    NCombatRoom? room = NCombatRoom.Instance;
    NCreature? creatureNode = room?.GetCreatureNode(owner);
    if (creatureNode?.Visuals is null || !GodotObject.IsInstanceValid(creatureNode.Visuals))
    {
      return null;
    }

    PackedScene? scene = ResourceLoader.Load<PackedScene>(ScenePath);
    if (scene is null)
    {
      GD.PushWarning($"WitchFormVfxController: failed to load scene at {ScenePath}");
      return null;
    }

    Node2D? instance = scene.InstantiateOrNull<Node2D>();
    if (instance is null)
    {
      GD.PushWarning($"WitchFormVfxController: failed to instantiate {ScenePath}");
      return null;
    }

    creatureNode.Visuals.AddChild(instance);
    creatureNode.Visuals.MoveChild(instance, 0);
    instance.Position = Vector2.Zero;

    if (room?.CombatVfxContainer is not null && GodotObject.IsInstanceValid(room.CombatVfxContainer))
    {
      instance.Call("attach_combat", room.CombatVfxContainer);
    }

    return new WitchFormVfxController(instance);
  }

  public void PulseStack()
  {
    if (!IsValid)
    {
      return;
    }

    _node!.Call("pulse_stack");
  }

  public void NotifyPreAttack(AttackCommand command)
  {
    if (!IsValid)
    {
      return;
    }

    Creature? target = command.SingleTarget ?? command.Attacker?.CombatState?.HittableEnemies.FirstOrDefault();
    if (target is null)
    {
      return;
    }

    NCreature? targetNode = NCombatRoom.Instance?.GetCreatureNode(target);
    if (targetNode is null || !GodotObject.IsInstanceValid(targetNode))
    {
      return;
    }

    _node!.Call("queue_pre_attack", targetNode.VfxSpawnPosition);
  }

  public void NotifyAttackHit(Creature target)
  {
    if (!IsValid)
    {
      return;
    }

    NCreature? targetNode = NCombatRoom.Instance?.GetCreatureNodeIncludingDying(target) ?? NCombatRoom.Instance?.GetCreatureNode(target);
    if (targetNode is null || !GodotObject.IsInstanceValid(targetNode))
    {
      return;
    }

    _node!.Call("trigger_attack_hit", targetNode.VfxSpawnPosition);
  }

  public void NotifyHurt()
  {
    if (!IsValid)
    {
      return;
    }

    _node!.Call("trigger_hurt");
  }

  public void NotifyBonusDraw(Player owner)
  {
    if (!IsValid)
    {
      return;
    }

    NCombatUi? ui = NCombatRoom.Instance?.Ui;
    if (LocalContext.IsMe(owner) && ui is not null
        && GodotObject.IsInstanceValid(ui.DrawPile)
        && GodotObject.IsInstanceValid(ui.Hand?.CardHolderContainer))
    {
      Vector2 deckCenter = ui.DrawPile.GlobalPosition + ui.DrawPile.Size * 0.5f;
      Control handContainer = ui.Hand.CardHolderContainer;
      Vector2 handCenter = handContainer.GlobalPosition + handContainer.Size * 0.5f;
      _node!.Call("trigger_draw", deckCenter, handCenter, true);
      return;
    }

    _node!.Call("trigger_draw", Vector2.Zero, Vector2.Zero, false);
  }

  public void Dismiss()
  {
    if (!IsValid)
    {
      _node = null;
      return;
    }

    _node!.Call("dismiss");
    _node = null;
  }
}
