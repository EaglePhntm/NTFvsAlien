import { createContext, useContext } from 'react';

import { SupplyPackData } from './types';

export const category_icon = {
  Operations: 'parachute-box',
  Weapons: 'fighter-jet',
  Smartguns: 'star',
  Explosives: 'bomb',
  Armor: 'hard-hat',
  Clothing: 'tshirt',
  Medical: 'medkit',
  Engineering: 'tools',
  Supplies: 'hamburger',
  Imports: 'boxes',
  Vehicles: 'road',
  'Tankette Parts': 'wrench',
  Factory: 'industry',
  Mining: 'gem',
  'Pending Order': 'shopping-cart',
};

// Shown indented below another category
export const category_parent = {
  'Tankette Parts': 'Vehicles',
};

export enum StaticMenus {
  PreviousPurchases = 'Previous Purchases',
  ExportHistory = 'Export History',
  AwaitingDelivery = 'Awaiting Delivery',
  PendingOrder = 'Pending Order',
  Requests = 'Requests',
  ApprovedRequests = 'Approved Requests',
  DeniedRequests = 'Denied Requests',
}

export const SupplyPacks = createContext<SupplyPackData | undefined>({
  '/datum': {
    name: 'Default Supply Pack',
    cost: 0,
    notes: 'Default supply pack',
    group: 'Default Group',
    contains: {
      '/obj/item': { amount: 1 },
    },
    container_name: 'Default Container',
    available_against_xeno_only: false,
    faction_lock: undefined,
  },
});

export function useSupplyPacks() {
  return useContext(SupplyPacks);
}
