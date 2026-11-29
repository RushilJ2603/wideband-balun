% Empty working folder for one simulation, in the system temp folder.

function d = sim_dir(name)
d = fullfile(tempdir, 'balun_sims', name);
if exist(d, 'dir')
    rmdir(d, 's');
end
mkdir(d);
end
