# make_figures.R - generates the four manuscript figures as PDF, EPS, and 300-dpi TIFF
# (color line art) in pistar/figures. Set PISTAR_FIG_PREVIEW to a directory to also
# write PNG previews. All panel titles live in the manuscript's Figure Captions page;
# the image files themselves carry no "Figure N." heading.
.libPaths(c('C:/Users/zhaod/AppData/Local/R/win-library/4.6', 'C:/Program Files/R/R-4.6.1/library', 'C:/Users/zhaod/AppData/Local/R/win-library/4.3'))
suppressPackageStartupMessages(library(ggplot2))
setwd('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/results')
figdir <- 'C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/figures'
dir.create(figdir, showWarnings = FALSE)
prevdir <- Sys.getenv('PISTAR_FIG_PREVIEW', '')
if (nzchar(prevdir)) dir.create(prevdir, showWarnings = FALSE, recursive = TRUE)

save_fig <- function(plot, name, w, h) {
  ggsave(file.path(figdir, paste0(name, '.pdf')), plot, width = w, height = h, bg = 'white')
  ggsave(file.path(figdir, paste0(name, '.eps')), plot, width = w, height = h, device = 'eps', bg = 'white')
  ggsave(file.path(figdir, paste0(name, '.tiff')), plot, width = w, height = h, dpi = 300,
         device = 'tiff', compression = 'lzw', bg = 'white')
  if (nzchar(prevdir)) ggsave(file.path(prevdir, paste0(name, '.png')), plot, width = w, height = h, dpi = 150, bg = 'white')
}

thememin <- theme_bw(base_size = 11) +
  theme(panel.grid.minor = element_blank(),
        strip.background = element_rect(fill = 'grey95', colour = 'grey40'),
        strip.text = element_text(face = 'bold', size = 10),
        legend.position = 'bottom',
        legend.title = element_blank(),
        legend.text = element_text(size = 8.5),
        legend.key.height = unit(0.32, 'cm'),
        plot.margin = margin(8, 12, 6, 8))

model_labels <- c(llm_gemma = 'Gemma 4 26B', llm_gptoss = 'GPT-OSS-120B',
                  llm_qwen38 = 'Qwen 3.8 27B', llm_qwen35 = 'Qwen 3.5 122B')
model_cols <- c(llm_gemma = '#1B9E77', llm_gptoss = '#D95F02',
                llm_qwen38 = '#7570B3', llm_qwen35 = '#E7298A')

## Figure 1: detection operating characteristics (Gemma 4 26B, 240 items)
d2 <- read.csv('study2_240_v5_partial.csv', stringsAsFactors = FALSE)
d2 <- d2[!duplicated(d2$key, fromLast = TRUE), ]
d2$f1[is.na(d2$f1)] <- 0
agg <- aggregate(f1 ~ pattern + rate + method, data = d2, FUN = mean)

g <- agg[agg$pattern == 'llm_gemma', ]
g$family <- ifelse(g$method %in% c('lz_std', 'lz_cv', 'md', 'psychsyn'),
                   'Conventional workhorses\n(blind lower tail)',
                   ifelse(g$method == 'ent_low',
                          'Entropy ratio\n(non-monotone)',
                          'Consistency tail\n(detecting)'))
g$family <- factor(g$family, levels = c('Consistency tail\n(detecting)',
                                        'Conventional workhorses\n(blind lower tail)',
                                        'Entropy ratio\n(non-monotone)'))
p1 <- ggplot(g, aes(rate, f1, group = method, colour = family, linetype = family)) +
  geom_line(linewidth = .65) +
  geom_point(size = 1.25) +
  scale_colour_manual(values = c('Consistency tail\n(detecting)' = '#2166AC',
                                 'Conventional workhorses\n(blind lower tail)' = '#B2182B',
                                 'Entropy ratio\n(non-monotone)' = '#E08214')) +
  scale_x_continuous(breaks = c(.1, .2, .3)) +
  coord_cartesian(ylim = c(-.02, 1.02)) +
  labs(x = expression('Contamination rate ' * pi), y = 'Mean F1 (10 replications)') +
  thememin +
  guides(colour = guide_legend(nrow = 1, byrow = TRUE), linetype = guide_legend(nrow = 1, byrow = TRUE)) +
  theme(legend.text = element_text(size = 8), legend.spacing.y = unit(.05, 'cm'))
save_fig(p1, 'figure1_rate_curves', 7, 4.5)

## Figure 2: footprint map (3 signature families x 3 mechanisms), 240 items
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
fm$mechanism <- factor(fm$mechanism, levels = c('coherent LLM (mean of 4)', 'random', 'straightline'),
                       labels = c('Coherent LLM\n(mean of 4)', 'Random', 'Straightline'))
fm$family <- factor(fm$family, levels = c('consistency', 'atypicality', 'similarity'),
                    labels = c('Consistency-tail\n(8 indices)', 'Atypicality\n(4 indices)',
                               'Between-respondent\nsimilarity (1)'))
p2 <- ggplot(fm, aes(mechanism, family, fill = f1)) +
  geom_tile(colour = 'white', linewidth = 1.2) +
  geom_text(aes(label = sprintf('%.2f', f1)), colour = 'white', fontface = 'bold', size = 5) +
  scale_fill_gradient(low = '#2166AC', high = '#B2182B', limits = c(0, 1), breaks = c(0, .25, .5, .75, 1), name = 'Mean F1') +
  labs(x = NULL, y = NULL) +
  thememin +
  theme(axis.text.x = element_text(angle = 0, hjust = .5),
        legend.position = 'bottom', legend.title = element_text(size = 9, hjust = .5),
        legend.title.position = 'top') +
  guides(fill = guide_colorbar(title.position = 'top', title.hjust = 0.5, barwidth = 12, barheight = .38))
save_fig(p2, 'figure2_footprint_map', 7, 3.7)

## Figure 3: model x scale fingerprints (four indices, 40 vs 240 items)
d40 <- read.csv('study2_results.csv', stringsAsFactors = FALSE)
d40 <- d40[!duplicated(paste(d40$pattern, d40$rate, d40$rep, d40$method), fromLast = TRUE), ]
d40$f1[is.na(d40$f1)] <- 0
sel <- c('irv', 'ls', 'ent_low', 'lz_high')
a40 <- aggregate(f1 ~ pattern + method, data = d40[d40$method %in% sel & d40$pattern %in% mechs, ], FUN = mean)
a240 <- aggregate(f1 ~ pattern + method, data = d2[d2$method %in% sel & d2$pattern %in% mechs, ], FUN = mean)
a40$scale <- '40 items'; a240$scale <- '240 items'
cmb <- rbind(a40, a240)
cmb$scale <- factor(cmb$scale, levels = c('40 items', '240 items'))
cmb$pattern <- factor(cmb$pattern, levels = mechs,
                      labels = c('Gemma 4 26B', 'GPT-OSS-120B', 'Qwen 3.8 27B', 'Qwen 3.5 122B', 'Random', 'Straightline'))
cmb$method <- factor(cmb$method, levels = c('irv', 'ls', 'ent_low', 'lz_high'),
                     labels = c('IRV', 'LS', 'ent_ratio', 'lz_high'))
p3 <- ggplot(cmb, aes(pattern, method, fill = f1)) +
  geom_tile(colour = 'white', linewidth = .8) +
  geom_text(aes(label = sprintf('%.2f', f1)), size = 3.1, colour = 'white', fontface = 'bold') +
  facet_wrap(~scale) +
  scale_fill_gradient(low = '#2166AC', high = '#B2182B', limits = c(0, 1), breaks = c(0, .25, .5, .75, 1), name = 'Mean F1') +
  labs(x = NULL, y = NULL) +
  thememin +
  theme(axis.text.x = element_text(angle = 20, hjust = 1),
        legend.position = 'bottom', legend.title = element_text(size = 9),
        legend.title.position = 'top') +
  guides(fill = guide_colorbar(title.position = 'top', title.hjust = 0.5, barwidth = 12, barheight = .38))
save_fig(p3, 'figure3_scale_fingerprints', 8.4, 4.4)

## Figure 4: Psi degradation and the certificate reading (single 2-panel file)
psi <- read.csv('psi_s2_240_results.csv', stringsAsFactors = FALSE)
psi <- psi[psi$pattern %in% names(model_labels), ]
am <- aggregate(cbind(d_alpha, d_mtheta) ~ pattern + rate, data = psi, FUN = mean)
am$model <- factor(am$pattern, levels = names(model_labels), labels = unname(model_labels))
long <- rbind(
  data.frame(model = am$model, rate = am$rate, panel = 'top', value = am$d_mtheta),
  data.frame(model = am$model, rate = am$rate, panel = 'bottom', value = am$d_alpha)
)
panel_levels <- c('Top:~d[hat(theta)]~"(SD)"', 'Bottom:~d[alpha]')
long$panel <- factor(long$panel, levels = c('top', 'bottom'), labels = panel_levels)
tol <- data.frame(panel = factor(panel_levels, levels = panel_levels), y = c(.20, .02))
ann <- data.frame(panel = factor(panel_levels[c(1, 1, 2)], levels = panel_levels),
                  x = c(.300, .158, .300), y = c(.205, .020, .0206),
                  hjust = c(1, 0, 1), vjust = c(0, 0, 0),
                  lab = c('tau==\'.20\'~SD', 'hat(pi)^"*" * (tau) %~~% \'.15\'', 'Delta*alpha==\'.02\''))
p4 <- ggplot(long, aes(rate, value, group = model, colour = model)) +
  geom_hline(yintercept = 0, colour = 'grey80', linewidth = .4) +
  geom_hline(data = tol, aes(yintercept = y), inherit.aes = FALSE, linetype = 'dashed', colour = 'grey35', linewidth = .55) +
  geom_vline(xintercept = .15, linetype = 'dotted', colour = 'black', linewidth = .65) +
  geom_line(linewidth = .65) +
  geom_point(size = 1.35) +
  geom_text(data = ann, aes(x = x, y = y, label = lab, hjust = hjust, vjust = vjust), inherit.aes = FALSE, parse = TRUE, size = 3.05) +
  facet_wrap(~panel, ncol = 1, scales = 'free_y', labeller = label_parsed) +
  scale_colour_manual(values = unname(model_cols), labels = unname(model_labels), name = NULL) +
  scale_x_continuous(breaks = c(.1, .2, .3), limits = c(.08, .365)) +
  labs(x = expression('Contamination rate ' * pi), y = 'Change from clean baseline') +
  thememin +
  guides(colour = guide_legend(nrow = 1, byrow = TRUE)) +
  theme(legend.text = element_text(size = 8.5), panel.spacing = unit(.55, 'lines'))
save_fig(p4, 'figure4_psi_degradation', 7, 6.8)

cat('figures written to', figdir, '\n')
cat(list.files(figdir), sep = '\n')
