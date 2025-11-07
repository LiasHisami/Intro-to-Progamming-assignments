% Q2 -> we first have to find the data we need, and then calculate the mean
    % trying to find the channels that are "occipital" and "frontal"
occipital_channels = contains(ch_names, "O");
frontal_channels = contains(ch_names, "F");
    % here the variables create a list of true and false values (true for every row that corresponds to occipital/frontal, 
    % false for those that don't

    % we need to find the column number that corresponds to 0.1s
time_index = find(times == 0.1);

    % we want to get the voltage data for all 200 trials (:), only for occipital channels, only at the the 0.1s time point (time_index)
occipital_data = eeg(:, occipital_channels, time_index);
frontal_data = eeg(:, frontal_channels, time_index);

    % we're extracting the data for the specific time point
    % 'all' is used because we want the average of the entire array, collapsed into a single number
mean_occipital = mean(occipital_data, 'all');
mean_frontal = mean(frontal_data, 'all');

fprintf('The mean occipital voltage at 0.1s is %f\n', mean_occipital) %0.421312
fprintf('The mean frontal voltage at 0.1s is %f\n', mean_frontal) %-0.053552


% Q3 -> we want to find the mean timecourse for each channel, averaged across the 200 images
    % mean(eeg, 1) collapses the 1st dimension (the 200 conditions) by averaging them, which results in a 1*63*140 array
    % calculates the average of all 200 image conditions for every single channel at every single time point
mean_over_conditions = mean(eeg, 1);
    % squeeze function is used to remove the useless dimension of size 1, so the new size becomes 63*140
mean_over_conditions_squeezed = squeeze(mean_over_conditions);

figure; % opens a new plot window
plot(times, mean_over_conditions_squeezed');
    % we transpose mean_over_condtions_squeezed here since the data is 63
    % channels * 140 times, and we want to plot each row (each channel's
    % timecourse)
    % through transposing, it becomes 140*63, so there will be 63 lines

xlabel('Time (s)'); ylabel('EEG voltage'); title('Mean timecourse for all channels');
    % observations: all the channels' averages show clear patterns of peaks and lows. 
    % seems like the entire brain is responding as a whole. 
    % many channels are peaking/dipping at the same time, probably bc of the ERPs
    % differences: the amplitude is not the same for every channel, and some are strongly positive while others strongly negative, 
    % likely due to the 63 electrodes tracking areas with different specializations


% Q4 
    % we're selecting the subsets of channels we need from the main 63x140 matrix
    % reminder: mean_over_conditions_squeezed = [63 x 140] avg. timecourse for all channels
    %            occipital_channels           = [63 x 1] logical 'mask' (true/false)
occipital_group = mean_over_conditions_squeezed(occipital_channels, :);
frontal_group = mean_over_conditions_squeezed(frontal_channels, :);
    % these lines use logical indexing to create new matrices (occipital/frontal_group) 
    % it selects only the rows where occipital/frontal_channels is true and takes all (:) 140 columns


    % now we're calculating the single average timecourse for each group.
    % 'occipital_group' is [num_occipital_channels x 140], so we average along dimension 1 (the channels) 
    % to collapse it into a [1 x 140] vector
mean_occipital_timecourse = mean(occipital_group, 1);
mean_frontal_timecourse = mean(frontal_group, 1);

figure;
    % occipital channels are plotted in blue
plot(times, mean_occipital_timecourse, 'b');
hold on;
    % frontal channels are plotted in red
plot(times, mean_frontal_timecourse, 'r');
hold off;
legend('Occipital', 'Frontal');
xlabel('Time (s)'); ylabel('Mean EEG voltage');
    % observations: the occipital channels have a very big amplitude with
    % big positive peaks and negative lows. The frontal channels are relatively flat in comparison
    % suggests that the frontal channels show little to no response to the
    % pictures, while the occipital channels are much more responsive


% Q5
    % we're selecting only the occipital channels from the original eeg data
occipital_all_data = eeg(:, occipital_channels, :);
    % and averaging across the occipital channels (dimension 2, so the result will be [200*140] instead of [200* num_occipital *140})
mean_occipital_all_trials = squeeze(mean(occipital_all_data, 2));

    % the 200*140 matrix contains the average occipital timecourse for each of the 200 image conditions
    % but we just need the first 2
trial_1 = mean_occipital_all_trials(1, :);
trial_2 = mean_occipital_all_trials(2, :);

    % we're plotting the two single trials together
figure;
plot(times, trial_1);
hold on;
plot(times, trial_2)
hold off;
legend('Image condition 1', 'Image condition 2')
    % observations: the two curves are very similar and broadly follow the same peaks and lows, 
    % and they look spikier than the averages plotted in the previous question
    % they're probably slightly different due to the noise from other brain activities being random from one second to the other