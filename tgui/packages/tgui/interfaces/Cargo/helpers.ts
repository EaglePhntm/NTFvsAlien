import { BooleanLike } from 'tgui-core/react';

import { useSupplyPacks } from './constants';
import { SupplyRequest } from './types';

export function getSupplyPurchaseTax(data: {
  personal_purchase?: BooleanLike;
  personal_purchase_tax?: number;
}) {
  return data.personal_purchase ? (data.personal_purchase_tax || 20) / 100 : 0;
}

export function getSupplyRequestCost(
  input: SupplyRequest | SupplyRequest[],
  tax = 0,
) {
  const supplyrequests = Array.isArray(input) ? input : [input];
  const totalCost = supplyrequests.reduce((sum, request) => {
    return sum + getSupplyRequestCostFromTypepathMap(request.packs, tax);
  }, 0);

  return totalCost;
}

export function getSupplyRequestCostFromTypepathMap(
  input: {
    [typepath: string]: { amount: number };
  },
  tax = 0,
) {
  const data = useSupplyPacks();
  if (!data) return 0;
  const totalCost = Object.entries(input).reduce(
    (sum, [typepath, { amount }]) => {
      const pack = data[typepath];
      return sum + (pack ? pack.cost * amount * (1 + tax) : 0);
    },
    0,
  );

  return totalCost;
}
