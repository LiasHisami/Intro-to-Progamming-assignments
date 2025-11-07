n_subjects = 60;
n_blocks = 6;
familiarity = {'familiar', 'unfamiliar'}; % defining factor 1 and 2

emotions = {'positive', 'neutral', 'negative'};

conditions = {}; % creates an epmty cell array that will later be filled
for a = 1:numel(factor1_familiarity) % numel(factor1_familiarity) = 2, so the outer loop runs twice:
                                    % first with a = 1 -> 'familiar', then with a = 2 -> 'unfamiliar'

    for b = 1:numel(factor2_emotion) % this inner loop runs 3 times
        conditions(end+1, :) = {factor1_familiarity{a}, factor2_emotion{b}};
                                % factor1_familiarity{a} retrieves one string
                                % {factor1_familiarity{a}, factor2_emotion{b}} creates a 1×2 cell array
                                % conditions(end+1, :) appends this 1×2 cell array as a new row at the bottom of conditions
    end
end

starters = [repelem({'familiar'}, n_subjects/2), repelem({'unfamiliar'}, n_subjects/2)];
starters = starters(randperm(n_subjects));  % randomize subject order


first_emotion = cell(1, n_subjects); % crates an empty cell array w/ 60 empty slots,
                                    % will store the final starting emotion

for group = {'familiar', 'unfamiliar'} % loops through each of the familiarity groups separately

    idx = find(strcmp(starters, group)); % finds the indices (subject number) that were assigned
                                        % to this group in the previous step (starters)

    n = numel(idx); % counts how many subjects are in this group

    emotion_assign = repmat(emotions, 1, n/numel(emotions)); % repmat() repeats the 'emotions' list 10 times
                                        % creates a balanced list of emotions for the 30 subjects

    emotion_assign = emotion_assign(randperm(n)); % shuffles the balanced list
    
    first_emotion(idx) = emotion_assign; % assigns the shuffled list to the corects subjects
end


fprintf('Generating pseudorandom block lists for %d subjects...\n\n', n_subjects);

% we initialize a cell array to store the block list for EVERY subject
% each cell will contain a 6x2 cell array of block definitions
all_subject_lists = cell(n_subjects, 1);

%  we loop through each subject to create their unique 6-block sequence
for i = 1:n_subjects
    
    % get this subject's counterbalanced starting conditions
    start_fam = starters{i};
    start_emo = first_emotion{i};
    
    % determines the "other" familiarity level
    if strcmp(start_fam, 'familiar')
        other_fam = 'unfamiliar';
    else
        other_fam = 'familiar';
    end
    
    % creates the pseudorandom emotion order 
    % finds the emotions that are NOT the starting emotion
    other_emos = setdiff(emotions, start_emo, 'stable');
    
    % randomizes the order of the other two emotion pairs
    other_emos_shuffled = other_emos(randperm(numel(other_emos)));
    
    % the full emotion order for this subject: [start_emotion, random_emotion_2, random_emotion_3]
    emotion_order = [start_emo, other_emos_shuffled];


    % builds the ull 6-Block list 
    subject_block_list = cell(n_blocks, 2); % This subject's final list of 6 blocks
    
    % loops through the 3 emotion pairs
    for j = 1:numel(emotion_order)
        current_emotion = emotion_order{j};
        
        % creates the 2 consecutive blocks for this emotion, order is fixed by 'start_fam'
        block1 = {start_fam, current_emotion};
        block2 = {other_fam, current_emotion};
        
        % calculate the correct rows in the 6-block list
        % j=1 -> rows 1, 2; j=2 -> rows 3, 4; j=3 -> rows 5, 6
        row1 = (j-1)*2 + 1;
        row2 = (j-1)*2 + 2;
        
        subject_block_list(row1, :) = block1; % the blocks are assigned
        subject_block_list(row2, :) = block2;
    end
    
    all_subject_lists{i} = subject_block_list; % the subject's complete list is stored
    
end

fprintf('Generation complete.\n\n');

% displays the block lists for the first 3 subjects as an example, to make sure it works
for i = 1:3
    fprintf('--- Subject %d ---\n', i);
    fprintf('Starts with: %s, %s\n', starters{i}, first_emotion{i});
    disp(all_subject_lists{i});
end

