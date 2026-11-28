function saveFigures(figures, output_prefix)
    %SAVEFIGURES Save all figures to disk
    
    for fig_idx = 1:length(figures)
        filename = sprintf('%s_figure%d.png', output_prefix, fig_idx);
        exportgraphics(figures{fig_idx}, filename, 'Resolution', 150);
        fprintf('  Saved: %s\n', filename);
    end
end