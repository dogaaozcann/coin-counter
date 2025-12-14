img = imread("3.jpg");

scaleFactor = 0.5;
img_small = imresize(img, scaleFactor);

gray = rgb2gray(img_small);
gray_f = imgaussfilt(gray, 2);

level = graythresh(gray_f);
bw = gray_f < level * 255;

bw = imfill(bw, "holes");
bw = bwareaopen(bw, 300);

[minR, maxR] = deal(20, 150);

[centers, radii] = imfindcircles(gray_f, [minR maxR], ...
    'Sensitivity', 0.92, 'ObjectPolarity','dark');

if isempty(radii)
    disp("Para bulunamadı."); return;
end

diam_px = 2 * radii;

d5  = 18.50;
d10 = 20.50;
d25 = 22.50;
d50 = 23.85;
d1  = 26.15;

ref = [d5, d10, d25, d50, d1];
names = ["5 kuruş","10 kuruş","25 kuruş","50 kuruş","1 TL"];
vals  = [0.05, 0.10, 0.25, 0.50, 1.00];

norm_px = diam_px / max(diam_px);   

norm_ref = ref / max(ref);          

labels = strings(length(norm_px),1);
values = zeros(length(norm_px),1);

for i = 1:length(norm_px)
    diffs = abs(norm_px(i) - norm_ref);
    [~, idx] = min(diffs);

    labels(i) = names(idx);
    values(i) = vals(idx);

    fprintf("Para %d → oran=%.3f → %s\n", i, norm_px(i), labels(i))
end

c5  = sum(labels=="5 kuruş");
c10 = sum(labels=="10 kuruş");
c25 = sum(labels=="25 kuruş");
c50 = sum(labels=="50 kuruş");
c1  = sum(labels=="1 TL");

total_money = sum(values);

fprintf("\n=== SONUÇ ===\n");
fprintf("5 kuruş : %d\n", c5);
fprintf("10 kuruş: %d\n", c10);
fprintf("25 kuruş: %d\n", c25);
fprintf("50 kuruş: %d\n", c50);
fprintf("1 TL    : %d\n", c1);
fprintf("Toplam: %.2f TL\n", total_money);

figure; imshow(img_small); hold on;
viscircles(centers, radii, 'LineWidth',2,'EdgeColor','yellow');

for i = 1:size(centers,1)
    text(centers(i,1), centers(i,2) + radii(i) + 15, labels(i), ...
        "Color","yellow","FontSize",14,"FontWeight","bold", ...
        "HorizontalAlignment","center");
end
title(sprintf("Toplam: %.2f TL", total_money));
