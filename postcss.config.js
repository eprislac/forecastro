module.exports = {
  content: [
    "./app/**/*.html.erb",
    "./app/helpers/**/*.rb",
    "./app/javascript/**/*.js",
  ],
  plugins: [
    require('postcss-import'),
    require('tailwindcss'),
    require('autoprefixer')
    require("postcss-nested"),
    require("postcss-flexbugs-fixes"),
  ]
}
