%% --- 0. load data and define parameters ---
clear; clc; close all;

load("data_assignment_5.mat");

% gets data dimension sizes
[numTrainTrials, numChannels, numTime] = size(eeg_train);
[numTestTrials, ~] = size(dnn_test);                        % ~ is placeholder to ignore the second output (number of features), since we only care about numTestTrials
[~, numTotalFeatures] = size(dnn_train);                    % we ignore the trial count

% defines experiment parameters -> arrays specified in the assignment, we will loop through them
trainAmounts = [250, 1000, 10000, 16540];
featureAmounts = [25, 50, 75, 100];

% "pre-allocate" matrices to store our final results
accuracies_by_data = zeros(length(trainAmounts), numTime); % will be a 4 x numTime matrix, each row will store the time course of accuracy for one of the trainAmounts
accuracies_by_feature = zeros(length(featureAmounts), numTime); % will be a 4 x numTime matrix for the results of the second experiment


%% --- 1. effect of training data amount -> trains and tests models using different amounts of training trials
fprintf('--- Part 1: Testing effect of data amount ---\n'); % lets us know which part of the script is running

for i = 1:length(trainAmounts)                              % runs 4 times
    
    currentNumTrials = trainAmounts(i);
    fprintf('Training with %d trials...\n', currentNumTrials);
    
    % --- 1a. subset the training data ---
    current_dnn_train = dnn_train(1:currentNumTrials, :);   % selects the first currentNumTrials rows (trials) and all columns (features) from dnn_train
    current_eeg_train = eeg_train(1:currentNumTrials, :, :); % selects the first currentNumTrials rows (trials), all columns (channels) and all pages (time points) from eeg_train
    
    % --- 1b. train the encoding models ---
    % re-initializea W (weights) and b (intercepts) to zero inside this loop, so each experiment starts fresh
    W = zeros(numTotalFeatures, numChannels, numTime);
    b = zeros(numChannels, numTime);
    
    for ch = 1:numChannels                                  % trains a separate model for each channel (ch) and time point (t)
        for t = 1:numTime
            
            % extracts EEG responses for one channel and one time point, but only for the subset of trials selected (like the first 250)
            y = current_eeg_train(:, ch, t);                
            
            % --- fit linear regression ---
            % creates the design matrix X with an intercept column
            X = [ones(currentNumTrials, 1), current_dnn_train]; % creates a single column vector of all ones, which represents the intercept (or bias b) term
            
            % Solve X*c = y for the unknown coefficients vector 'c'
            coefficients = X \ y;
            
            % saves the parameters
            W(:, ch, t) = coefficients(2:end); % weights, correspond to the DNN features
            b(ch, t)    = coefficients(1);     % intercept, corresponds to the column of ones created above
        end
    end                                         % ends the t and ch loops. Here, W and b are fully trained for the current currentNumTrials
    
    % --- 1c. Test the models ---
    % now, we use the trained W and b to predict eeg_test from dnn_test
    eeg_pred = zeros(numTestTrials, numChannels, numTime);      % pre allocated a matrix to store the predictions on the test data
    for ch = 1:numChannels
        for t = 1:numTime                                       % we loop again through each channel and time point to make predictions
            % gets the saved model parameters (weights and intercept)
            current_w = W(:, ch, t);
            current_b = b(ch, t);
            
            % predict: y_pred = X_test * w + b
            eeg_pred(:, ch, t) = dnn_test * current_w + current_b;
                % -> is the linear regression prediction equation.
                % the full dnn_test matrix (all test trials) is multiplied by the weights vector (current_W), then intercept (current_b) is added
                % result is a vector of predicted EEG responses for this channel/time
        end
    end
    
    % --- 1d. calculate accuracy ---
    % we calculate the Pearson correlation between predicted and actual EEG for each channel and time point
    channel_accuracies = zeros(numChannels, numTime);
    for ch = 1:numChannels
        for t = 1:numTime
            
            actual = eeg_test(:, ch, t);                        % correlates the vector of predictions with the vector of actual data
            predicted = eeg_pred(:, ch, t);
            
            r_matrix = corrcoef(actual, predicted);             % corrcoef() calcultes the Pearson correlation, returns a 2x2 matrix
            channel_accuracies(ch, t) = r_matrix(1, 2);         % gets the off-diagonal element r_matrix(1, 2), since we're interested in the correlation between actual and predicted
        end
    end
    
    % average accuracy across all channels for this time course
    accuracies_by_data(i, :) = mean(channel_accuracies, 1);     % result is a single 1xnumTime vector, which we store in the i-th row of the final results matrix
    
    fprintf('Done.\n');
end                         % this whole process (subset, train, test, correlate) repeats 4 times

% --- 1e. plots the results for Part 1 ---
figure;
plot(accuracies_by_data'); % we use the transpose because plot draws lines based on columns. Our matrix is [4 x numTime], 
                            % so transposing it makes it [numTime x 4] -> numTime is thus on the x-axis and we get 4 separate lines (one for each data amount)
hold on;
xlabel('Time Point');
ylabel('Prediction Accuracy (Pearson r)');
title('Effect of Training Data Amount on Encoding Accuracy');
% creates labels for the legend
legend_labels_data = string(trainAmounts) + " trials";
legend(legend_labels_data, 'Location', 'best');
hold off;


%% --- 2. effect of DNN Feature Amount ---            
fprintf('\n--- Part 2: Testing effect of feature amount ---\n');

for j = 1:length(featureAmounts)
    
    currentNumFeatures = featureAmounts(j);
    fprintf('Training with %d features...\n', currentNumFeatures);
    
    % --- 2a. subsets the features ---
    % we use ALL trials, but only the first 'currentNumFeatures'
    current_dnn_train = dnn_train(:, 1:currentNumFeatures); % We select all rows (trials) but only the first currentNumFeatures columns (features)
    current_dnn_test = dnn_test(:, 1:currentNumFeatures); % IMPORTANT: we must apply the exact same feature selection to the test data
    
    % --- 2b. trains the encoding models ---
    W = zeros(currentNumFeatures, numChannels, numTime);    % note: W matrix is now smaller since it only needs to sore weights for the usbset of features
 
    b = zeros(numChannels, numTime);
    
    for ch = 1:numChannels
        for t = 1:numTime
            
            % extracts EEG responses (using ALL trials, inlike in part 1)
            y = eeg_train(:, ch, t); % [numTrainTrials x 1]
            
            % --- Fit linear regression (NO TOOLBOX NEEDED) ---
            X = [ones(numTrainTrials, 1), current_dnn_train];   % column of ones must now have numTrainTrials rows to match current_dnn_train
            coefficients = X \ y;
            
            % saves parameters
            W(:, ch, t) = coefficients(2:end);
            b(ch, t)    = coefficients(1);
        end
    end
    
    % --- 2c. tests the models ---
    eeg_pred = zeros(numTestTrials, numChannels, numTime);
    for ch = 1:numChannels
        for t = 1:numTime
            current_w = W(:, ch, t);
            current_b = b(ch, t);
            
            % predicts using the SUBSET of test features
            eeg_pred(:, ch, t) = current_dnn_test * current_w + current_b;      % accuracy calculation is the same as in part 1, but now we store the
                                                                                % final 1x numTime vector in the j- th row of accuracies_by_feature
        end
    end
    
    % --- 2d. calculates accuracy ---
    channel_accuracies = zeros(numChannels, numTime);
    for ch = 1:numChannels
        for t = 1:numTime
            actual = eeg_test(:, ch, t);
            predicted = eeg_pred(:, ch, t);
            
            r_matrix = corrcoef(actual, predicted);
            channel_accuracies(ch, t) = r_matrix(1, 2);
        end
    end
    
    % average accuracy across all channels
    accuracies_by_feature(j, :) = mean(channel_accuracies, 1);
    
    fprintf('Done.\n');
end

% --- 2e. plots the results for Part 2 ---
figure;
plot(accuracies_by_feature');
hold on;
xlabel('Time Point');
ylabel('Prediction Accuracy (Pearson r)');
title('Effect of DNN Feature Amount on Encoding Accuracy');
% Create labels for the legend
legend_labels_features = string(featureAmounts) + " features";
legend(legend_labels_features, 'Location', 'best');
hold off;

fprintf('\nAll analyses complete.\n');


% Observations: 1. there is a strict ranking of performance: the model with 100 features performs the best, followed by 75, then 50 and 25 features performs the worst.
% Magnitude of difference: The difference is substantial. The 25-feature model peaks around correlation r=0.55, while the 100-feature model reaches nearly r=0.65.
% Temporal structure: time 0–16 -> accuracy is near zero, since the brain hasn't reacted to the image yet.
    % Time 17–25: big spike in accuracy -> likely represents the visual cortex processing the image.
    % Time 30+: accuracy stays high but fluctuates, likely represents later cognitive processing?

% 2. Reason for this pattern: no overfitting happening here yet, since in this specific range (25 to 100 features), adding more features gave the model more useful information. 
% in this specific case, we have 16,540 training trials and only 100 features. Since we have so much data, we could probably increase the features to 500 or 1000 before we started 
% seeing the accuracy drop due to overfitting