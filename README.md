# exam2


## Part 2
- get method on geting the list of articles with a array list type of json response
- post method to save article passing the user and article in the body and returns a success/failed message
- for deduplication, check first if article id exist in the list of save article of the user

### db design

#### User table

- userId - UUID - pk

- userID/email - varchar (depends on project specs)
- password - varchar (encrypted)
- name - varchar (depends on project specs)

#### Article table
- articleId - varchar - pk
- title - varchar (depends on project specs)
- authorId - fk
- content - varchar (depends on project specs)

#### Author table
- authorID - pk
- authorName - varchar (depends on project specs)

#### Saved table
- userID - fk
- article - fk
- savedDate - timestamp

**edge case** - then the save request will return a not found error show user a corresponding error message for that edge case


## Part 3
- What state management approach did you use, and why?

  mostly the reason is that i am used to using riverpod and less boilerplate
- What would you choose for a large existing codebase vs. a greenfield project?
  
    for existing projects, will depend on how complex the architture is i think and what the team is used to already. if the project already follow a BLOC architecture, then i think it will be better to use Bloc/Cubit. if not they can either use Bloc or Riverpod.

    for greenfield projects, this will depend on the product roadmap. if in the future the app will be a large interprise app with very heavy features, i think Bloc is better.
  if not then prefer the app to use riverpod instead.

- What assumptions did you make that you'd normally clarify with the team first?
  
  db table design and structure. since there are times that some data can be static that does not need to have its own table. like with the author.
  I seperated it in a different table because I am assuming that can there are users that are authors or there will be a feature to filter out article by author.
  and currently followed what is stated on the task like i will ask if the save article should be recorded in a array or DB because it was not stated properly.


- What did you cut from your implementation, and why?
  
  having a list of saved article list. because it was not stated in the in the task but in real life scenario i will ask the project manager if they just miss adding that part on the task.

- What would you add or change with another hour?

  add refresh for refetching and array to save the articles details to emulate save in DB. also not satisfied with the layout design of the cards because there is a lot of space and overall not like the current design.