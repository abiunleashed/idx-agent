import { Image } from 'expo-image';
import { Link } from 'expo-router';
import { Pressable, StyleSheet, View } from 'react-native';

import { ThemedText } from '@/components/themed-text';
import { Stars } from '@/components/ui';
import { VoteButtons } from '@/components/vote-buttons';
import { Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { useI18n } from '@/i18n';
import { formatIDRRange, percent } from '@/lib/format';
import { summarize } from '@/lib/stats';
import type { Motorcycle, Review } from '@/types';

/**
 * Pinterest-style card. `imageHeight` varies per card so the two columns stagger.
 * Shows the first owner photo if one exists, otherwise a coloured placeholder.
 */
export function MotorcycleCard({ bike, reviews, imageHeight }: { bike: Motorcycle; reviews: Review[]; imageHeight: number }) {
  const theme = useTheme();
  const { t } = useI18n();
  const summary = summarize(reviews);
  const photo = reviews.flatMap((r) => r.photos)[0];

  return (
    <View style={styles.card}>
      <Link href={{ pathname: '/motor/[id]', params: { id: bike.id } }} asChild>
        <Pressable style={({ pressed }) => pressed && { opacity: 0.85 }}>
          <View style={[styles.cover, { height: imageHeight, backgroundColor: bike.tint }]}>
            {photo ? (
              <Image source={{ uri: photo.uri }} style={StyleSheet.absoluteFill} contentFit="cover" />
            ) : (
              <View style={styles.coverText}>
                <ThemedText style={styles.coverBrand}>{bike.brand.toUpperCase()}</ThemedText>
                <ThemedText style={styles.coverModel}>{bike.model}</ThemedText>
              </View>
            )}
            {summary && (
              <View
                style={[
                  styles.pill,
                  {
                    backgroundColor: summary.worthYes >= 0.5 ? theme.positive : theme.negative,
                  },
                ]}>
                <ThemedText style={styles.pillText}>
                  {percent(summary.worthYes)} {t('worthIt')}
                </ThemedText>
              </View>
            )}
          </View>
          <View style={styles.meta}>
            <ThemedText type="smallBold" numberOfLines={1}>
              {bike.brand} {bike.model}
            </ThemedText>
            {summary ? (
              <View style={styles.row}>
                <Stars value={summary.avgOverall} size={12} />
                <ThemedText type="small" themeColor="textSecondary">
                  {summary.avgOverall.toFixed(1)} · {summary.count} {summary.count === 1 ? t('review') : t('reviews')}
                </ThemedText>
              </View>
            ) : (
              <ThemedText type="small" themeColor="textSecondary">
                {t('noReviewsYet')}
              </ThemedText>
            )}
            <ThemedText style={styles.price} themeColor="textSecondary" numberOfLines={1}>
              {formatIDRRange(bike.priceMinIDR, bike.priceMaxIDR)}
            </ThemedText>
          </View>
        </Pressable>
      </Link>
      <View style={styles.votes}>
        <VoteButtons motorcycleId={bike.id} />
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  card: { marginBottom: Spacing.three },
  cover: { borderRadius: 18, overflow: 'hidden', justifyContent: 'flex-end' },
  coverText: { padding: Spacing.three },
  coverBrand: {
    color: 'rgba(255,255,255,0.7)',
    fontSize: 11,
    lineHeight: 14,
    fontWeight: 700,
    letterSpacing: 1.5,
  },
  coverModel: { color: '#fff', fontSize: 22, lineHeight: 26, fontWeight: 700 },
  pill: {
    position: 'absolute',
    top: Spacing.two,
    left: Spacing.two,
    borderRadius: 999,
    paddingHorizontal: 8,
    paddingVertical: 2,
  },
  pillText: { color: '#fff', fontSize: 11, lineHeight: 16, fontWeight: 700 },
  meta: { paddingTop: Spacing.two, paddingHorizontal: Spacing.one, gap: 2 },
  row: { flexDirection: 'row', alignItems: 'center', gap: Spacing.one },
  price: { fontSize: 12, lineHeight: 16 },
  votes: { paddingTop: Spacing.two, paddingHorizontal: Spacing.one },
});
