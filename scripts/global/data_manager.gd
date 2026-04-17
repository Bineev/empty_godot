extends Node

# здесь добавляем енамы, словари и константы

enum CardTargetType { SELF, ENEMY }

enum CardType { SKILL, TALENT }

enum CardStatusType { VENOM, FROST, BLEED, BURN, BLIND, EVADE, POWER, PRECISION, REGEN }

enum IntentType { ATTACK, DEFEND, BUFF, DEBUFF, WAIT }

const CARD_SIZE : Vector2 = Vector2(110, 150)

const CARD_ART_SIZE : Vector2 = Vector2(90, 65)
