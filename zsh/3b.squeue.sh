alias qsub='sbatch'
alias qdel='scancel'
alias qstat='squeue --format="%i;%j;%T;%M;%P;%.3D;%R" --me | column -s=";" -t'
alias qjq='squeue --me --json | jq "[.jobs[] | {
  jobid: .job_id,
  partition: .partition,
  reason: .state_reason,
  name: .name,
  state: .job_state,
  run_time: .run_time,
  start_time: .start_time,
  nodes: .node_count
}]"'
alias qyq='squeue --format="%i;%j;%T;%M;%S;%P;%D;%R" --me | yq -p=csv --csv-separator=";" -o=yaml'
