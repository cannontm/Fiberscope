function y = clip(x, lower, upper)
    %CLIP Clip values to range [lower, upper]
    y = max(lower, min(upper, x));
end
