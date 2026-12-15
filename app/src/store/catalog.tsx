import { createContext, useCallback, useContext, useEffect, useState, type ReactNode } from 'react';

import { MOTORCYCLES } from '@/data/motorcycles';
import { supabase } from '@/lib/supabase';
import type { Category, Motorcycle } from '@/types';

/**
 * The bike catalog. Comes from the `motorcycles` table when Supabase is configured,
 * otherwise from the built-in list in data/motorcycles.ts.
 */
type CatalogStore = {
  motorcycles: Motorcycle[];
  loading: boolean;
  error: string | null;
  reload: () => Promise<void>;
  getMotorcycle: (id: string | undefined) => Motorcycle | undefined;
};

const CatalogContext = createContext<CatalogStore | null>(null);

type MotorcycleRow = {
  id: string;
  brand: string;
  model: string;
  category: Category;
  generation: string;
  price_min_idr: number;
  price_max_idr: number;
  tint: string;
};

export function CatalogProvider({ children }: { children: ReactNode }) {
  const [motorcycles, setCars] = useState<Motorcycle[]>(supabase ? [] : MOTORCYCLES);
  const [loading, setLoading] = useState(!!supabase);
  const [error, setError] = useState<string | null>(null);

  const reload = useCallback(async () => {
    if (!supabase) return;
    setLoading(true);
    const { data, error: err } = await supabase
      .from('motorcycles')
      .select('id, brand, model, category, generation, price_min_idr, price_max_idr, tint')
      .order('brand');
    setError(err?.message ?? null);
    if (data)
      setCars(
        (data as MotorcycleRow[]).map((r) => ({
          id: r.id,
          brand: r.brand,
          model: r.model,
          category: r.category,
          generation: r.generation,
          priceMinIDR: Number(r.price_min_idr),
          priceMaxIDR: Number(r.price_max_idr),
          tint: r.tint,
        })),
      );
    setLoading(false);
  }, []);

  useEffect(() => {
    reload();
  }, [reload]);

  const getMotorcycle = (id: string | undefined) => motorcycles.find((c) => c.id === id);
  return <CatalogContext.Provider value={{ motorcycles, loading, error, reload, getMotorcycle }}>{children}</CatalogContext.Provider>;
}

export function useCatalog(): CatalogStore {
  const ctx = useContext(CatalogContext);
  if (!ctx) throw new Error('useCatalog must be used inside <CatalogProvider>');
  return ctx;
}
