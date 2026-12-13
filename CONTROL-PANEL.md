# Control panel (Pages CMS)

## One-time setup
1. Create a GitHub repository and upload this whole folder, including `.pages.yml`.
2. Publish the site from that repository (GitHub Pages, Netlify, Cloudflare Pages, or your host's Git deploy), so that saved changes go live.
3. Sign in at https://app.pagescms.org with GitHub, install its GitHub App for the repository, and open the repository.

Everyone who edits needs write access to the repository, or an invitation from inside Pages CMS.

## Editing
Change something, then click Save. Pages CMS commits it to GitHub and the site updates after your host redeploys.

## Testing on your computer
Opening `index.html` by double click no longer shows the menu. Run this in the folder and open http://localhost:8000

    python -m http.server

## Still in the code
Design, section headings, mixer flavours, açaí flavours, allergens, and the "Extra Boba +1€" labels in the header and mixer.

## Using it on another website
1. Put the changeable content in JSON files, for example `content/site.json`:

       { "title": "My shop", "products": [ { "name": "Item", "price": 5 } ] }

2. Describe those files in `.pages.yml` in the repository root:

       media:
         input: img
         output: img
       content:
         - name: site
           label: Site
           type: file
           path: content/site.json
           fields:
             - { name: title, type: string }
             - name: products
               type: object
               list: true
               fields:
                 - { name: name, type: string }
                 - { name: price, type: number }

3. Make the page read the file:

       <script>
       fetch('content/site.json', { cache: 'no-cache' })
         .then(r => r.json())
         .then(data => { document.querySelector('h1').textContent = data.title; });
       </script>

4. Connect the new repository in Pages CMS.

Docs: https://pagescms.org/docs
