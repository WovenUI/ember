'use strict';

if (typeof module !== 'undefined') {
  module.exports = {
    test_page: 'tests/index.html?hidepassed',
    cwd: 'dist-tests',
    disable_watching: true,
    launch_in_ci: ['Chrome'],
    launch_in_dev: ['Chrome'],
    browser_start_timeout: 120,
    // The coverage build posts window.__coverage__ here after the run.
    middleware: [
      (app) =>
        app.post('/__coverage__', (req, res) => {
          const chunks = [];
          req.on('data', (chunk) => chunks.push(chunk));
          req.on('end', () => {
            const fs = require('node:fs');
            fs.mkdirSync(`${__dirname}/.nyc_output`, { recursive: true });
            fs.writeFileSync(`${__dirname}/.nyc_output/coverage-final.json`, Buffer.concat(chunks));
            res.end();
          });
        }),
    ],
    browser_args: {
      Chrome: {
        ci: [
          // --no-sandbox is needed when running Chrome inside a container
          process.env.CI ? '--no-sandbox' : null,
          '--headless=new',
          '--disable-dev-shm-usage',
          '--disable-software-rasterizer',
          '--mute-audio',
          '--remote-debugging-port=0',
          '--window-size=1440,900',
        ].filter(Boolean),
      },
    },
  };
}
