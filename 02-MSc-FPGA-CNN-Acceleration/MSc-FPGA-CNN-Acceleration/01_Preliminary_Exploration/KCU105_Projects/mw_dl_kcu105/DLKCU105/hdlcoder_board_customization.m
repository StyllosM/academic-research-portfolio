function [boardList, workflow] = hdlcoder_board_customization
% Board plugin registration file
boardList = { 'DLKCU105.plugin_board' };
workflow  = hdlcoder.Workflow.DeepLearningProcessor;
end