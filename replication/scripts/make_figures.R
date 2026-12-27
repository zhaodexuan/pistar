# Figure generation for the pi-star manuscript (4 PDFs)
.libPaths(c('C:/Users/zhaod/AppData/Local/R/win-library/4.6', 'C:/Program Files/R/R-4.6.1/library', 'C:/Users/zhaod/AppData/Local/R/win-library/4.3'))
suppressPackageStartupMessages(library(ggplot2))
setwd('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/results')
figdir <- 'C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/figures'
dir.create(figdir, showWarnings = FALSE)
thememin <- theme_bw(base_size = 11) + theme(panel.grid.minor = element_blank())

## Figure 1: detection rate curves (gemma, 240 items)
d2 <- read.csv('study2_240_v5_partial.csv', stringsAsFactors = FALSE)
d2 <- d2[!duplicated(d2$key, fromLast = TRUE), ]
d2$f1[is.na(d2$f1)] <- 0
agg <- aggregate(f1 ~ pattern + rate + method, data = d2, FUN = mean)
g <- agg[agg$pattern == 'llm_gemma', ]
g$family <- ifelse(g$method %in% c('lz_std', 'lz_cv', 'md', 'psychsyn'), 'Conventional lower-tail (blind)',
  ifelse(g$method == 'ent_low', 'ent_ratio (non-monotone)', 'Consistency-tail (detecting)'))
p1 <- ggplot(g, aes(rate, f1, group = method, color = family, linetype = family)) +
  geom_line(linewidth = .7) + geom_point(size = 1.4) +
  scale_color_manual(values = c('Conventional lower-tail (blind)' = '#B2182B', 'ent_ratio (non-monotone)' = '#E08214', 'Consistency-tail (detecting)' = '#2166AC')) +
  scale_x_continuous(breaks = c(.1, .2, .3)) + coord_cartesian(ylim = c(-.02, 1.02)) +
  labs(x = expression('Contamination rate ' * pi), y = 'Mean F1 (10 replications)',
       title = 'Figure 1. Detection operating characteristics (Gemma 4 26B, 240 items)') +
  thememin + theme(legend.position = c(.35, .75), legend.title = element_blank(), legend.background = element_rect(fill = 'white', color = 'grey80'))
ggsave(file.path(figdir, 'figure1_rate_curves.pdf'), p1, width = 7, height = 4.6)

## Figure 2: footprint map (3 signatures x 3 mechanisms), S2-240
fam <- list(consistency = c('lz_high', 'u3poly', 'gnormedpg', 'mapdev_low', 'vr_low', 'ent_low', 'irv', 'ls'),
            atypicality = c('lz_std', 'lz_cv', 'md', 'psychsyn'),
            similarity = c('twin_high'))
mechs <- c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline')
fm <- do.call(rbind, lapply(names(fam), function(f) {
  do.call(rbind, lapply(c('coherent LLM (mean of 4)', 'random', 'straightline'), function(m) {
    pats <- if (m == 'coherent LLM (mean of 4)') c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35') else m
    v <- mean(agg[agg$pattern %in% pats & agg$method %in% fam[[f]], ]$f1)
    data.frame(family = f, mechanism = m, f1 = v)
  }))
}))
fm$mechanism <- factor(fm$mechanism, levels = c('coherent LLM (mean of 4)', 'random', 'straightline'))
fm$family <- factor(fm$family, levels = c('consistency', 'atypicality', 'similarity'),
  labels = c('Consistency-tail\n(8 indices)', 'Atypicality\n(4 indices)', 'Between-respondent\nsimilarity (1)'))
p2 <- ggplot(fm, aes(mechanism, family, fill = f1)) +
  geom_tile(color = 'white', linewidth = 1.2) +
  geom_text(aes(label = sprintf('%.2f', f1)), color = 'white', fontface = 'bold', size = 5) +
  scale_fill_gradient(low = '#2166AC', high = '#B2182B', limits = c(0, 1), name = 'Mean F1') +
  labs(x = NULL, y = NULL, title = 'Figure 2. The footprint map: paradigm families x mechanisms (240 items)') +
  thememin + theme(axis.text.x = element_text(angle = 15, hjust = 1))
ggsave(file.path(figdir, 'figure2_footprint_map.pdf'), p2, width = 7, height = 3.6)

## Figure 3: model x scale fingerprints (lz-side + flatness side)
d40 <- read.csv('study2_results.csv', stringsAsFactors = FALSE)
d40 <- d40[!duplicated(paste(d40$pattern, d40$rate, d40$rep, d40$method), fromLast = TRUE), ]
d40$f1[is.na(d40$f1)] <- 0
sel <- c('irv', 'ls', 'ent_low', 'lz_high')
a40 <- aggregate(f1 ~ pattern + method, data = d40[d40$method %in% sel & d40$pattern %in% mechs, ], FUN = mean)
a240 <- aggregate(f1 ~ pattern + method, data = d2[d2$method %in% sel & d2$pattern %in% mechs, ], FUN = mean)
a40$scale <- '40 items'; a240$scale <- '240 items'
cmb <- rbind(a40, a240); cmb$scale <- factor(cmb$scale, levels = c('40 items', '240 items'))
cmb$pattern <- factor(cmb$pattern, levels = mechs)
p3 <- ggplot(cmb, aes(pattern, method, fill = f1)) +
  geom_tile(color = 'white', linewidth = .8) +
  geom_text(aes(label = sprintf('%.2f', f1)), size = 3.1, color = 'white', fontface = 'bold') +
  facet_wrap(~scale) +
  scale_fill_gradient(low = '#2166AC', high = '#B2182B', limits = c(0, 1), name = 'Mean F1') +
  labs(x = NULL, y = NULL, title = 'Figure 3. Scale-length fingerprints: the same adversaries, two scale lengths') +
  thememin + theme(axis.text.x = element_text(angle = 20, hjust = 1))
ggsave(file.path(figdir, 'figure3_scale_fingerprints.pdf'), p3, width = 8.4, height = 4)

## Figure 4: Psi degradation + certificate crossings
psi <- read.csv('psi_s2_240_results.csv', stringsAsFactors = FALSE)
psi$pattern <- factor(psi$pattern, levels = c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline'))
am <- aggregate(cbind(d_alpha, d_mtheta) ~ pattern + rate, data = psi[psi$pattern != 'none', ], FUN = mean)
pal <- c('#1B9E77', '#D95F02', '#7570B3', '#E7298A', 'grey55', 'black')
p4 <- ggplot(am, aes(rate, d_mtheta, group = pattern, color = pattern)) +
  geom_hline(yintercept = 0, color = 'grey70') +
  geom_line(linewidth = .7) + geom_point(size = 1.5) +
  geom_hline(yintercept = c(-.10, -.20), linetype = 'dashed', color = 'grey40') +
  annotate('text', x = .295, y = -.115, label = expression(tau == .10 * SD), size = 3, hjust = 1) +
  annotate('text', x = .295, y = -.215, label = expression(tau == .20 * SD), size = 3, hjust = 1) +
  scale_color_manual(values = pal, name = NULL) +
  scale_x_continuous(breaks = c(.1, .2, .3)) +
  labs(x = expression('Contamination rate ' * pi), y = expression('Screened-out mean shift ' * d[hato] * ' (SD)'),
       title = 'Figure 4a. Unscreened mean degradation by generator (240 items)') +
  thememin + theme(legend.position = 'right')
ggsave(file.path(figdir, 'figure4a_psi_curves.pdf'), p4, width = 7, height = 4.4)
p4b <- ggplot(am, aes(rate, d_alpha, group = pattern, color = pattern)) +
  geom_hline(yintercept = 0, color = 'grey70') +
  geom_line(linewidth = .7) + geom_point(size = 1.5) +
  scale_color_manual(values = pal, name = NULL) +
  scale_x_continuous(breaks = c(.1, .2, .3)) +
  labs(x = expression('Contamination rate ' * pi), y = expression(d[alpha]),
       title = 'Figure 4b. Alpha degradation by generator (240 items)') +
  thememin + theme(legend.position = 'right')
ggsave(file.path(figdir, 'figure4b_alpha_curves.pdf'), p4b, width = 7, height = 4.4)
cat('figures written to', figdir, '\n')
cat(list.files(figdir), sep = '\n')
