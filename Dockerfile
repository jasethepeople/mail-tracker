FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY package.json package-lock.json ./
COPY node_modules ./node_modules
COPY dist ./dist
COPY db ./db
COPY public ./public
RUN chown -R node:node /app && chmod -R a+rX /app/dist /app/db /app/public
USER node
EXPOSE 3000
CMD ["node", "dist/server.js"]
