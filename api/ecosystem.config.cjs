// pm2 setup for the local load-test backend: WORKERS processes in cluster mode, like production
// would run with `pm2 start ... -i N`. TypeScript runs through tsx, as `npm start` does.
module.exports = {
    apps: [
        {
            name: "levelup-backend",
            script: "src/index.ts",
            exec_mode: "cluster",
            instances: Number(process.env.WORKERS || 1),
            interpreter: "node",
            node_args: ["--import", "tsx"],
        },
    ],
};
